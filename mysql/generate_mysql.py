"""Generate a fresh disposable MySQL schema/seed from the ERD and corrected workbook.
Run with Python 3 and openpyxl from repository root: python mysql/generate_mysql.py
Does not connect to or change any database.
"""
from pathlib import Path
import re, collections, sqlite3, json
import openpyxl

ROOT=Path(__file__).resolve().parent.parent
DBML=ROOT/'docs/erd/BOOGILOG_ERD_v1.dbml'
XLSX=ROOT/'raw/BOOGILOG_2026_school_data.xlsx'
OUT=ROOT/'mysql'

def quoted(x):
    return '`'+x+'`'
def cols(xs):
    return '('+', '.join(quoted(x.strip()) for x in xs)+')'
def esc(v):
    if v is None or v=='': return 'NULL'
    if isinstance(v,bool): return 'TRUE' if v else 'FALSE'
    if isinstance(v,(int,float)): return str(v)
    return "'"+str(v).replace("'","''")+"'"

def ddl(source,engine='mysql'):
    tables={}; refs=[]
    for name, body in re.findall(r'^Table (\w+) \{\n(.*?)^\}',source,re.M|re.S):
        columns=[]; indices=[]; in_index=False
        for line in body.splitlines():
            line=line.strip()
            if not line or line.startswith(('Note:', '//')): continue
            if line=='indexes {': in_index=True; continue
            if line=='}': in_index=False; continue
            if in_index:
                m=re.fullmatch(r'\(([^)]+)\)(?: \[([^]]+)\])?',line)
                if not m: raise ValueError(line)
                names=[i.strip() for i in m[1].split(',')]; mode=m[2] or ''
                indices.append((names,mode))
            else:
                m=re.fullmatch(r'(\w+) ([^ ]+)(?: \[([^]]+)\])?',line)
                if not m: raise ValueError(line)
                field,typ,opts=m[1],m[2],m[3] or ''
                if typ=='course_name_status':
                    typ="ENUM('verified','spacing_variant','needs_review')" if engine=='mysql' else 'TEXT'
                if engine=='sqlite':
                    typ=re.sub(r'decimal\([^)]*\)','NUMERIC',typ)
                    if 'increment' in opts: typ='INTEGER'
                clauses=[quoted(field),typ]
                if 'pk' in opts: clauses+=['PRIMARY KEY']
                if 'not null' in opts: clauses+=['NOT NULL']
                if 'unique' in opts: clauses+=['UNIQUE']
                if 'increment' in opts and engine=='mysql': clauses+=['AUTO_INCREMENT']
                d=re.search(r'default: (.*)$',opts)
                if d: clauses+=['DEFAULT',d[1]]
                columns.append(' '.join(clauses))
        tables[name]=(columns,indices)
    def parse_side(x):
        t,c=x.split('.',1)
        return t,[i.strip() for i in c.strip('()').split(',')]
    for a,rel,b in re.findall(r'^Ref: (.+?) ([>-]) (.+)$',source,re.M):
        t1,c1=parse_side(a);t2,c2=parse_side(b)
        if rel=='-': t1,c1,t2,c2=t2,c2,t1,c1
        refs.append((t1,c1,t2,c2))
    statements=[]
    for table,(columns,indices) in tables.items():
        lines=list(columns)
        for i,(names,mode) in enumerate(indices):
            if mode=='pk': lines+=['PRIMARY KEY '+cols(names)]
            elif mode=='unique': lines+=['UNIQUE '+cols(names)]
            elif engine=='mysql': lines+=['KEY '+quoted('idx_'+str(i))+' '+cols(names)]
        if engine=='sqlite':
            for t1,c1,t2,c2 in refs:
                if t1==table: lines+=['FOREIGN KEY '+cols(c1)+' REFERENCES '+quoted(t2)+cols(c2)]
        statements.append('CREATE TABLE '+quoted(table)+' (\n  '+',\n  '.join(lines)+'\n)'+(' ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci' if engine=='mysql' else '')+';')
    if engine=='mysql':
        seen=set()
        for i,(t1,c1,t2,c2) in enumerate(refs):
            sig=(t1,tuple(c1),t2,tuple(c2))
            if sig in seen: raise ValueError(sig)
            seen.add(sig)
            statements.append('ALTER TABLE '+quoted(t1)+' ADD CONSTRAINT '+quoted('fk_'+str(i+1).zfill(2))+' FOREIGN KEY '+cols(c1)+' REFERENCES '+quoted(t2)+cols(c2)+';')
    return '\n\n'.join(statements)+'\n',len(tables),len(refs)

def master(w):
    rows={}
    def add(table,columns,values):
        rows[table]=(columns.split(),list(values))
    def sheet(n):
        records=list(w[n].values); return [tuple(r)+(None,)*(len(records[0])-len(r)) for r in records[1:]]
    units=sheet('전공학과65')
    add('academic_units','unit_id college_name department_name unit_name unit_type reference_year pdf_page review_status',[r[:8] for r in units if r[0]])
    add('extracurricular_programs','program_id program_name support_area activity_type operating_period points_guide notes pdf_page recruitment_status',[r[:9] for r in sheet('비교과355') if r[0]])
    # Preserve name conflicts instead of choosing one arbitrary label.
    names=collections.defaultdict(set); records=[]; offerings=[]
    for semester in (1,2):
        for r in sheet(f'2026-{semester}_과목_검수본'):
            code,name,raw,review,status,pages,memo=r[:7]
            if not code: continue
            if not name:
                names.setdefault(code,set())
                continue
            names[code].add(name)
            records.append((code,2026,semester,name,raw,review,status,pages,memo))
    curriculum=[]; missing=[]
    mapping={'웹공학트랙':'T038','융합보안학과':'T048','AI응용학과':'T047','디자인대학 UXUI 관련 트랙':'T031'}
    for i,r in enumerate(sheet('공식웹_교육과정'),2):
        unit,year,term,cat,code,name,credits,typ,yr,url,status=r[:11]
        if not code: missing.append((unit,name));continue
        names[code].add(name)
        if cat=='전선(상호)': cat,status='전선',f'{status}, 상호인정'
        curriculum.append((i,unit,mapping[unit],year,term,cat,code,code,name,credits,typ,yr,url,status))
    for i,r in enumerate(sheet('공식웹_교육과정_추가'),100002):
        uid,unit,year,term,cat,code,name,credits,off,origin,url,date=r[:12]
        if not code: missing.append((unit,name));continue
        names[code].add(name)
        if cat=='전선(상호)': cat,origin='전선',f'{origin}, 상호인정'
        curriculum.append((i,unit,uid,year,term,cat,code,code,name,credits,'공식 웹 교육과정','2026년 조사 '+str(date),url,'2026 개설 '+str(off)+' / '+str(origin)))
    verified_codes={r[0] for r in records if r[6]=='있음'} | {r[6] for r in curriculum}
    catalog=[]
    for code, variants in sorted(names.items()):
        variants=sorted(variants)
        if not variants:
            catalog.append((code,None,'needs_review'))
        elif len(variants)==1:
            catalog.append((code,variants[0] if code in verified_codes else None,'verified' if code in verified_codes else 'needs_review'))
        elif code in verified_codes and len({re.sub(r'\s+','',n) for n in variants})==1:
            catalog.append((code,max(variants,key=len),'spacing_variant'))
        else:
            catalog.append((code,None,'needs_review'))
    # Match API develop 488820c (tools/seed/extract_school_seed.py).
    # Keep raw-only catalog entries for source/demo FK integrity; engine offerings
    # use only the API catalog. O is historical evidence, not a 2027 guarantee.
    observed={r[0]:r for r in sheet('2026_학기비교') if r[0]}
    audits=[{r[0]:r for r in sheet(f'2026-{semester}_과목_검수본') if r[0]} for semester in (1,2)]
    def offered_semesters(code):
        found=[]
        for semester,audit in enumerate(audits,1):
            _,_,_,verdict,section,*_=audit.get(code,(None,)*7)
            marked=code in observed and observed[code][1+semester]=='O'
            if section=='있음' or (marked and verdict!='대응표에만 나옴'):
                found.append(semester)
        return found
    engine_catalog={}
    for c in curriculum:
        engine_catalog.setdefault(c[6],(c[8],'verified'))
    for code in sorted(set(audits[0]) | set(audits[1])):
        if code in engine_catalog or not offered_semesters(code): continue
        audit_rows=[audit[code] for audit in audits if code in audit]
        variants={re.sub(r'\s+','',r[1] or ''):r[1] for r in audit_rows}
        if len(variants)!=1 or '' in variants: continue
        engine_catalog[code]=(next(iter(variants.values())).strip(),
                              'verified' if any(r[4]=='있음' for r in audit_rows) else 'needs_review')
    combined={r[0]:r[1:] for r in catalog}
    combined.update(engine_catalog)
    catalog=[(code,*combined[code]) for code in sorted(combined)]
    offerings=[(code,2026,semester) for code in sorted(engine_catalog) for semester in offered_semesters(code)]
    # A course_offerings row must have source evidence for the same semester.
    existing={r[:3] for r in records}
    for code,year,semester in offerings:
        if (code,year,semester) in existing: continue
        audit=audits[semester-1].get(code)
        comparison=observed.get(code)
        label=(audit[1] if audit else None) or (comparison[1] if comparison else None)
        if not label:
            raise ValueError(f'Missing evidence label: {code}/{semester}')
        records.append((code,year,semester,label,None,
                        '학기비교 O 기반(분반 검수 미확인)','학기비교 O',None,
                        '2026_학기비교의 O; 실제 분반 확인 여부와 구분'))
    records.sort(key=lambda r:(r[2],r[0]))
    add('course_catalog','course_code course_name name_status',catalog)
    add('course_source_records','course_code academic_year semester reported_name extracted_name review_status offering_status pdf_pages memo',records)
    add('course_offerings','course_code academic_year semester',offerings)
    add('curriculum_courses','source_row source_unit_name academic_unit_id recommended_year recommended_semester completion_category reported_course_code catalog_course_code reported_course_name credits source_type curriculum_year_note source_url review_status',curriculum)
    rules=[]
    for i,r in enumerate(sheet('학사규칙10'),2):
        id,cat,typ,adm,target,summary,unit,ref,caution=r[:9]
        rules.append(('학사규칙10',i,id,cat,adm,typ,target,summary,unit,ref,caution,'엑셀 원문'))
    for i,r in enumerate(sheet('공식웹_학사규칙'),2):
        cat,target,summary,caution,url,basis=r[:6]
        rules.append(('공식웹_학사규칙',i,None,cat,None,None,target,summary,None,url,caution,basis))
    add('graduation_rules','source_sheet source_row rule_id category admission_scope completion_type target_scope rule_summary rule_unit source_reference caution source_basis',rules)
    # Snapshot of API develop 488820c; unresolved policy stays out of VERIFIED.
    requirements = [
        (None, 2016, None, None, "TOTAL_CREDITS", ">=", 130, "CREDIT", "학사규칙10", 9, "VERIFIED", "교과 130학점 이상 (R008)"),
        (None, 2016, None, None, "GENERAL_CREDITS", ">=", 31, "CREDIT", "학사규칙10", 9, "VERIFIED", "교양 31학점 이상 (R008)"),
        (None, 2016, None, None, "MAJOR_CREDITS", ">=", 78, "CREDIT", "학사규칙10", 9, "VERIFIED", "전공 78학점 이상 (R008)"),
        (None, 2017, None, "융합전공Ⅰ", "TRACK_CREDITS", ">=", 39, "CREDIT", "학사규칙10", 2, "VERIFIED", "트랙별 총 39 (R001/R002)"),
        (None, 2017, None, "융합전공Ⅰ", "TRACK_FOUNDATION_CREDITS", ">=", 3, "CREDIT", "학사규칙10", 2, "VERIFIED", "전공기초 3"),
        (None, 2017, None, "융합전공Ⅰ", "TRACK_REQUIRED_CREDITS", ">=", 15, "CREDIT", "학사규칙10", 2, "VERIFIED", "전공필수 15"),
        (None, 2017, None, "융합전공Ⅰ", "TRACK_ELECTIVE_CREDITS", ">=", 21, "CREDIT", "학사규칙10", 2, "VERIFIED", "전공선택 21"),
        (None, 2017, None, "심화전공", "TRACK_CREDITS", ">=", 78, "CREDIT", "학사규칙10", 6, "VERIFIED", "학과·전공 하나만 이수: 총 78 (R005)"),
        (None, 2017, None, "심화전공", "TRACK_FOUNDATION_CREDITS", ">=", 3, "CREDIT", "학사규칙10", 6, "VERIFIED", "전공기초 3"),
        (None, 2017, None, "심화전공", "TRACK_REQUIRED_CREDITS", ">=", 15, "CREDIT", "학사규칙10", 6, "VERIFIED", "전공필수 15"),
        (None, 2017, None, "심화전공", "TRACK_ELECTIVE_CREDITS", ">=", 60, "CREDIT", "학사규칙10", 6, "VERIFIED", "전공선택 60"),
        *[(unit, 2017, None, "심화전공", key, ">=", value, "CREDIT", "학사규칙10", 6, "VERIFIED", note)
          for unit in ("T046", "T047", "T048")  # 창의융합대학 학과 (홈페이지 6218 전공 이수학점)
          for key, value, note in (("TRACK_REQUIRED_CREDITS", 21, "창의융합대학 학과 전공필수 21"),
                                   ("TRACK_ELECTIVE_CREDITS", 54, "창의융합대학 학과 전공선택 54"))],
        (None, 2016, None, None, "EXTRA_POINTS", ">=", 800, "POINT", "학사규칙10", 10, "VERIFIED", "비교과 800P (R009)"),
        (None, 2016, None, None, "EXTRA_POINTS_PER_SEMESTER", "<=", 200, "POINT", None, None, "VERIFIED", "학기당 200P 인정, 초과분 200P 한도 이월 (공식웹_학사규칙)"),
        (None, 2016, None, None, "MAX_CREDITS_PER_SEMESTER", "<=", 18, "CREDIT", "학사규칙10", 11, "VERIFIED", "학기당 최대 18학점 (R010, 학사경고 예외는 미반영)"),
        (None, 2016, None, None, "HONOR_GPA_THRESHOLD", ">=", 4.0, "GPA", "학사규칙10", 11, "VERIFIED", "직전 학기 평점 4.0 이상이면 (R010 성적우수 예외, 예린 확인 12/22)"),
        (None, 2016, None, None, "HONOR_MIN_CREDITS", ">=", 15, "CREDIT", None, None, "VERIFIED", "성적우수는 직전 학기 15학점 이상 취득, F 없음도 필요 (2026-1 학업이수가이드 6쪽)"),
        (None, 2016, None, None, "HONOR_MAX_CREDITS_PER_SEMESTER", "<=", 21, "CREDIT", "학사규칙10", 11, "VERIFIED", "21학점까지 신청 가능 (성적우수, 예린 확인 12/22)"),
        (None, 2024, None, None, "GENERAL_REQUIRED_CREDITS", ">=", 13, "CREDIT", None, None, "PENDING", "24학번 교필 13 — 학번별 차이 확인 전이라 엔진 미사용"),
        # 전기·전필 초과분의 전선 인정은 학교 확인 중이라 넣지 않음 (규칙이 없으면 인정). 인정하지 않는다고 확인되면
        # CORE_EXCESS_AS_ELECTIVE 를 값 0, VERIFIED 로 추가
    ]
    add('graduation_requirements','academic_unit_id admission_year_from admission_year_to completion_type requirement_key comparison_operator requirement_value value_unit source_sheet source_row verification_status rule_note',requirements)
    return rows,missing

def seed_sql(rows):
    output=[]
    for table,(columns,records) in rows.items():
        if not records:continue
        for j in range(0,len(records),200):
            batch=records[j:j+200]
            output.append('INSERT INTO '+quoted(table)+' '+cols(columns)+' VALUES\n'+',\n'.join('  ('+', '.join(esc(v) for v in r)+')' for r in batch)+';')
    return '\n\n'.join(output)+'\n'

def main():
    source=DBML.read_text(encoding='utf-8')
    mysql,n,m=ddl(source); emulation,_,_=ddl(source,'sqlite')
    w=openpyxl.load_workbook(XLSX,read_only=True)
    rows,missing=master(w)
    order=['academic_units','course_catalog','course_source_records','course_offerings','curriculum_courses','extracurricular_programs','graduation_rules','graduation_requirements']
    rows={t:rows[t] for t in order}
    sql=seed_sql(rows)
    # Verify every table/column plus duplicate and foreign-key constraints in an in-memory relational DB.
    c=sqlite3.connect(':memory:'); c.execute('PRAGMA foreign_keys=ON')
    c.executescript(emulation);c.executescript(sql)
    demo=(ROOT/'demo_seed/boogilog_demo_seed.sql').read_text(encoding='utf-8')
    demo=re.sub(r'^SET NAMES .*?;\s*','',demo,flags=re.M)
    demo=demo.replace('START TRANSACTION;','BEGIN;')
    c.executescript(demo)
    if c.execute('PRAGMA foreign_key_check').fetchall(): raise RuntimeError('Foreign key violation')
    assert c.execute('SELECT count(*) FROM users WHERE synthetic=TRUE AND display_name IS NOT NULL').fetchone()[0]==16
    assert c.execute("SELECT count(*) FROM course_offerings WHERE course_code='V020012' AND academic_year=2026 AND semester=1").fetchone()[0]==1
    assert c.execute("SELECT count(*) FROM curriculum_courses WHERE academic_unit_id='T031'").fetchone()[0]==23
    assert c.execute("SELECT count(*) FROM graduation_requirements WHERE completion_type='심화전공' AND verification_status='VERIFIED'").fetchone()[0]==10
    counts={t:c.execute('SELECT count(*) FROM '+quoted(t)).fetchone()[0] for t in rows}
    counts.update({t:c.execute('SELECT count(*) FROM '+quoted(t)).fetchone()[0] for t in ['users','posts','roadmaps','roadmap_blocks']})
    (OUT/'01_schema.sql').write_text('-- ERD v1 generated schema. Run only on a NEW disposable database.\nSET NAMES utf8mb4;\n\n'+mysql,encoding='utf-8')
    (OUT/'02_school_seed.sql').write_text('-- Workbook-derived school master. Run after 01_schema.sql, before demo_seed.\nSET NAMES utf8mb4;\nSTART TRANSACTION;\n'+sql+'COMMIT;\n',encoding='utf-8')
    report={'tables':n,'foreign_keys':m,'counts':counts,'curriculum_without_code':len(missing),'validation':'SQLite relational emulation; actual MySQL execution required'}
    (OUT/'validation.json').write_text(json.dumps(report,ensure_ascii=False,indent=2)+'\n',encoding='utf-8')
    print(json.dumps(report,ensure_ascii=False,indent=2))

if __name__=='__main__': main()
