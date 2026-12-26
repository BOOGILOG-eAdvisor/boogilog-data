"""Compare school data with an API checkout, without connecting to MySQL.
Usage: python mysql/check_engine_parity.py ../boogilog-api/src/main/resources/data.sql
Only run with the team's trusted seed files.
"""
import argparse
import collections
import re
import sqlite3
from pathlib import Path
from generate_mysql import ROOT, DBML, ddl

FIELDS = {
    'academic_units': '*',
    'course_catalog': 'course_code,course_name,name_status',
    'course_offerings': 'course_code,academic_year,semester',
    'curriculum_courses': 'source_unit_name,academic_unit_id,recommended_year,recommended_semester,completion_category,reported_course_code,catalog_course_code,reported_course_name,credits',
    'extracurricular_programs': '*',
    'graduation_requirements': 'academic_unit_id,admission_year_from,admission_year_to,completion_type,requirement_key,comparison_operator,requirement_value,value_unit,source_sheet,source_row,verification_status,rule_note',
}

def load(path):
    conn=sqlite3.connect(':memory:')
    conn.executescript(ddl(DBML.read_text(encoding='utf-8'),'sqlite')[0])
    for match in re.finditer(r'^INSERT INTO `?(\w+)`? .*?;\n',path.read_text(encoding='utf-8'),re.M|re.S):
        if match[1] in FIELDS:
            conn.executescript(match[0])
    return conn

def main():
    p=argparse.ArgumentParser(description=__doc__)
    p.add_argument('api_data_sql',type=Path)
    args=p.parse_args()
    api=load(args.api_data_sql)
    data=load(ROOT/'mysql/02_school_seed.sql')
    ok=True
    for table,fields in FIELDS.items():
        a=collections.Counter(api.execute(f'SELECT {fields} FROM {table}'))
        d=collections.Counter(data.execute(f'SELECT {fields} FROM {table}'))
        missing=a-d; extra=d-a
        # Raw-only catalog codes stay available to demo/source foreign keys.
        # A conflicting row for an API code still fails.
        raw_only=table=='course_catalog' and all(r[0] not in {x[0] for x in a} for r in extra)
        good=bool(a) and not missing and (not extra or raw_only)
        print(f'{table}: API={sum(a.values())} MySQL={sum(d.values())} missing={sum(missing.values())} extra={sum(extra.values())} {"PASS" if good else "FAIL"}')
        if not good:
            print(' missing sample:',list(missing)[:5])
            print(' extra sample:',list(extra)[:5])
        ok &= good
    raise SystemExit(0 if ok else 1)

if __name__=='__main__': main()
