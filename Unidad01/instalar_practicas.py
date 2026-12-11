"""Instala y comprueba las prácticas únicamente en los contenedores bryan240078."""
import csv
import json
import subprocess
from datetime import datetime, timezone
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
PRIVATE = ROOT / 'privado'
ENV = dict(line.split('=', 1) for line in (ROOT/'Unidad01/.env').read_text().splitlines()
           if line and not line.startswith('#') and '=' in line)
SECRETS = [v for k,v in ENV.items() if k.endswith('PASSWORD')]

def safe(text):
    for value in SECRETS:
        text = text.replace(value, '[CLAVE OCULTA]')
    return text

def command(args, data=None):
    result = subprocess.run(args, input=data, text=True, capture_output=True, encoding='utf-8')
    if result.returncode:
        raise RuntimeError(safe(result.stderr + result.stdout))
    return result.stdout

def mysql(sql, app=False, headers=True):
    user = 'AppWeb' if app else 'root'
    shell = ('IFS= read -r MYSQL_PWD; export MYSQL_PWD; ' if app else 'export MYSQL_PWD="$MYSQL_ROOT_PASSWORD"; ')
    shell += f'exec mysql -u{user} --batch --raw --default-character-set=utf8mb4 '
    shell += '' if headers else '--skip-column-names '
    shell += 'db_test'
    if app:
        sql = ENV['APPWEB_DB_PASSWORD'] + '\n' + sql
    return command(['docker','exec','-i','bryan240078_mysql','sh','-c',shell],sql)

def scalar(sql):
    return int(mysql(sql, headers=False).strip())

def script(path):
    return mysql((ROOT/path).read_text(encoding='utf-8'))

def quote(value):
    return "'" + str(value).replace('\\','\\\\').replace("'","''") + "'"

def install():
    for name in ['mysql','postgres']:
        project = command(['docker','inspect','--format','{{index .Config.Labels "com.docker.compose.project"}}',f'bryan240078_{name}']).strip()
        if project != 'bryan240078':
            raise RuntimeError('El contenedor no pertenece al proyecto bryan240078')
    for name in ['00_extend_base.sql','05_account_activity.sql','01_people.sql','02_commerce_schema.sql','03_trace_categories.sql']:
        script('Practica03/scripts/'+name)
    if scalar("SELECT COUNT(*) FROM information_schema.TABLES WHERE TABLE_SCHEMA='db_test' AND TABLE_NAME='usuarios'"):
        script('Practica03/scripts/04_archive_legacy_users.sql')
    print('Esquema de comercio y auditoría instalados.', flush=True)

    with (ROOT/'Practica02/seeds/tb_products_5000.csv').open(encoding='utf-8',newline='') as f:
        products=list(csv.DictReader(f))
    assert len(products)==5000
    existing=scalar("SELECT COUNT(*) FROM tb_products WHERE sku LIKE 'B240078-%'")
    if existing not in (0,5000):
        raise RuntimeError('La carga de productos está incompleta; revisar antes de continuar')
    if not existing:
        inserts=[]
        for row in products:
            created=datetime.strptime(row['creation_date'],'%d/%m/%Y %H:%M').strftime('%Y-%m-%d %H:%M:%S')
            updated=datetime.strptime(row['last_update'],'%d/%m/%Y %H:%M').strftime('%Y-%m-%d %H:%M:%S')
            inserts.append('('+','.join(quote(v) for v in [row['id'],row['sku'],row['name'],row['description'],row['current_price'],row['current_stock'],row['status'],created,updated,'bryan.javier'])+')')
        sql='START TRANSACTION;\n'
        for offset in range(0,len(inserts),250):
            sql+='INSERT INTO tb_products(id,sku,name,description,price,stock,status,created_at,last_update,seller_nickname) VALUES '+','.join(inserts[offset:offset+250])+';\n'
        mysql(sql+'COMMIT;\n')
    categories={'TEC':'Teclados','MOU':'Ratones','MON':'Monitores','HUB':'Conectividad USB','AUD':'Audio','SSD':'Almacenamiento','CAB':'Redes','SOP':'Soportes','CAM':'Cámaras','MIC':'Micrófonos'}
    for code,name in categories.items():
        mysql('INSERT IGNORE INTO tbc_categories(name) VALUES('+quote(name)+');\n'
              'INSERT IGNORE INTO tbd_products_categories(product_id,category_id) SELECT p.id,c.id FROM tb_products p JOIN tbc_categories c ON c.name='+quote(name)+' WHERE p.sku LIKE '+quote('B240078-'+code+'-%')+';')
    print('5000 productos sintéticos de Bryan cargados.', flush=True)
    script('Practica03/scripts/05_generate_users.sql')
    for batch,count,gender,country,min_age,max_age,active in [('test1',500,'M','US',18,80,100),('test2',2000,None,None,19,35,100),('test3',5000,None,None,18,80,80)]:
        present=scalar('SELECT COUNT(*) FROM tb_users WHERE nickname LIKE '+quote('p03-'+batch+'-%'))
        if present not in (0,count):raise RuntimeError('Lote parcial: '+batch)
        if not present:
            params=[quote(batch),str(count),quote(gender) if gender else 'NULL',quote(country) if country else 'NULL',str(min_age),str(max_age),str(active)]
            mysql('START TRANSACTION; CALL sp_generate_practica03_users('+','.join(params)+'); COMMIT;')
    for name in ['07_inventory_event.sql','08_link_product_providers.sql','09_category_coverage.sql']:
        script('Practica03/scripts/'+name)
    mysql('SET GLOBAL event_scheduler=ON;')
    print('7500 cuentas sintéticas, perfiles, categorías y proveedores preparados.', flush=True)

    for name in ['01_case1.sql','02_case1_roles.sql','04_case2.sql','06_case3.sql','08_case4.sql','10_case5.sql']:
        script('Practica04/scripts/'+name)
    cases=[('03_run_case1.sql','C1-'),('05_run_case2.sql','C2-'),('07_run_case3.sql','C3-'),('09_run_case4.sql','C4-'),('11_run_case5.sql','C5-')]
    case_outputs=[]
    for index,(name,prefix) in enumerate(cases,1):
        marker='C5-' if index==5 else prefix
        table='tb_payment_methods' if index==5 else 'tb_payments'
        column='payment_reference' if index==5 else 'provider_reference'
        if index==1:
            present=scalar("SELECT COUNT(*) FROM tb_buyer_orders o JOIN tb_users u ON u.id=o.buyer_ID WHERE u.nickname='p04-c1-bryan240078-01' AND o.fulfillment_status='Delivered'")
        else:
            present=scalar('SELECT COUNT(*) FROM '+table+' WHERE '+column+' LIKE '+quote(marker+'bryan240078-01%'))
        if not present:
            result=mysql((ROOT/'Practica04/scripts'/name).read_text(encoding='utf-8'),app=True)
            case_outputs.append(f'CASO {index}\n'+result)
        print(f'Caso {index}: comprobado.',flush=True)

    command(['docker','cp',str(ROOT/'Practica02/seeds/tb_products_5000.csv'),'bryan240078_postgres:/tmp/tb_products_5000.csv'])
    pg_import=(ROOT/'Unidad01/sql/importar_productos_5000_postgresql.sql').read_text(encoding='utf-8')
    command(['docker','exec','-i','bryan240078_postgres','sh','-c','exec psql -U "$POSTGRES_USER" -d "$POSTGRES_DB" -v ON_ERROR_STOP=1'],pg_import)
    evidence='VERIFICACION DEL VPS DE BRYAN\nUTC: '+datetime.now(timezone.utc).isoformat()+'\nProyecto: bryan240078\nDirectorio: /home/bryan/universidad/bdn240078\n\n'
    evidence+=mysql("SELECT VERSION() AS version_mysql; SELECT COUNT(*) AS tablas FROM information_schema.TABLES WHERE TABLE_SCHEMA=DATABASE() AND TABLE_TYPE='BASE TABLE'; SELECT COUNT(*) AS triggers FROM information_schema.TRIGGERS WHERE TRIGGER_SCHEMA=DATABASE(); SELECT COUNT(*) AS productos FROM tb_products; SELECT COUNT(*) AS cuentas FROM tb_users; SELECT COUNT(*) AS perfiles FROM tb_people;")
    evidence+='\nLOTES\n'+script('Practica03/queries/verify_user_batches.sql')
    evidence+='\nAUDITORIA\n'+script('Practica04/queries/verify_audit_coverage.sql')
    evidence+='\nCOMPRAS\n'+mysql('SELECT ID,subtotal,fulfillment_status FROM tb_buyer_orders ORDER BY ID;')
    evidence+='\n'+'\n'.join(case_outputs)
    evidence+='\nPOSTGRESQL\n'+command(['docker','exec','bryan240078_postgres','sh','-c','exec psql -U "$POSTGRES_USER" -d "$POSTGRES_DB" -c "SELECT version(); SELECT COUNT(*) AS productos FROM tb_products;"'])
    out=ROOT/'Unidad01/evidencias/verificacion_vps.txt'
    out.write_text('\n'.join(line.rstrip() for line in safe(evidence).splitlines()).rstrip()+'\n',encoding='utf-8')
    assert scalar("SELECT COUNT(*) FROM information_schema.TABLES WHERE TABLE_SCHEMA=DATABASE() AND TABLE_TYPE='BASE TABLE'")==25
    assert scalar("SELECT COUNT(*) FROM information_schema.TRIGGERS WHERE TRIGGER_SCHEMA=DATABASE()")==72
    assert scalar("SELECT COUNT(*) FROM tb_products WHERE sku LIKE 'B240078-%'")==5000
    assert scalar('SELECT COUNT(*) FROM tb_buyer_orders')==5
    print('Verificación final correcta: 25 tablas, 72 triggers y cinco escenarios de compra. Evidencia guardada.',flush=True)

if __name__=='__main__':
    install()
