"""Genera el catálogo sintético del laboratorio de Bryan (240078)."""
import csv
import random
from datetime import datetime, timedelta
from pathlib import Path

def generar(destino: Path) -> None:
    rng = random.Random(240078)
    familias = [
        ('TEC', 'Teclado', 240), ('MOU', 'Mouse', 120),
        ('MON', 'Monitor', 1800), ('HUB', 'Hub USB', 180),
        ('AUD', 'Audífonos', 300), ('SSD', 'Unidad SSD', 700),
        ('CAB', 'Cable de red', 80), ('SOP', 'Soporte de escritorio', 250),
        ('CAM', 'Cámara web', 450), ('MIC', 'Micrófono', 600),
    ]
    inicio = datetime(2026, 9, 1, 8)
    with destino.open('w', newline='', encoding='utf-8') as stream:
        writer = csv.writer(stream, lineterminator='\n')
        writer.writerow(['id', 'sku', 'name', 'description', 'current_price',
                         'current_stock', 'status', 'creation_date', 'last_update'])
        for ordinal in range(1, 5001):
            codigo, nombre, base = familias[(ordinal - 1) % len(familias)]
            fecha = inicio + timedelta(minutes=ordinal * 3)
            actualizado = fecha + timedelta(days=rng.randrange(1, 31))
            writer.writerow([
                1000 + ordinal, f'B240078-{codigo}-{ordinal:05}',
                f'{nombre} DataLab {ordinal:05}',
                f'Registro sintético de {nombre.lower()} para pruebas de inventario de Bryan. Serie {ordinal:05}.',
                f'{(base * 100 + rng.randrange(500, 95001)) / 100:.2f}',
                rng.randrange(5, 201), 1,
                fecha.strftime('%d/%m/%Y %H:%M'), actualizado.strftime('%d/%m/%Y %H:%M'),
            ])

if __name__ == '__main__':
    generar(Path(__file__).with_name('tb_products_5000.csv'))
    print('Catálogo sintético de Bryan: 5000 productos generados.')
