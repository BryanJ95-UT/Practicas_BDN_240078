"""Obtiene un resumen público de la instalación, sin credenciales."""
import json
from datetime import datetime, timezone
from instalar_practicas import ROOT, mysql, scalar, command

def verificar():
    data=json.loads(mysql((ROOT/'Practica03/docs/conteos.sql').read_text(encoding='utf-8'),headers=False).strip())
    (ROOT/'Practica03/docs/conteos.json').write_text(json.dumps(data,ensure_ascii=False,indent=2)+'\n',encoding='utf-8')
    summary={
        'capturado_utc':datetime.now(timezone.utc).isoformat(),
        'proyecto':'bryan240078',
        'directorio':'/home/bryan/universidad/bdn240078',
        'tablas':scalar("SELECT COUNT(*) FROM information_schema.TABLES WHERE TABLE_SCHEMA=DATABASE() AND TABLE_TYPE='BASE TABLE'"),
        'columnas':scalar("SELECT COUNT(*) FROM information_schema.COLUMNS c JOIN information_schema.TABLES t ON t.TABLE_SCHEMA=c.TABLE_SCHEMA AND t.TABLE_NAME=c.TABLE_NAME WHERE c.TABLE_SCHEMA=DATABASE() AND t.TABLE_TYPE='BASE TABLE'"),
        'triggers':scalar("SELECT COUNT(*) FROM information_schema.TRIGGERS WHERE TRIGGER_SCHEMA=DATABASE()"),
        'productos_sinteticos':scalar("SELECT COUNT(*) FROM tb_products WHERE sku LIKE 'B240078-%'"),
        'cuentas_sinteticas':scalar("SELECT COUNT(*) FROM tb_users WHERE nickname REGEXP '^p03-test[123]-[0-9]{5}$'"),
        'pedidos':scalar('SELECT COUNT(*) FROM tb_buyer_orders'),
    }
    assert summary['tablas']==25 and summary['columnas']==223 and summary['triggers']==72
    assert summary['productos_sinteticos']==5000 and summary['cuentas_sinteticas']==7500 and summary['pedidos']==5
    (ROOT/'Unidad01/evidencias/resumen_vps.json').write_text(json.dumps(summary,indent=2)+'\n',encoding='utf-8')
    print(json.dumps(summary))

if __name__=='__main__':
    verificar()
