import re

file_path = 'MANUAL_USUARIO.md'
with open(file_path, 'r', encoding='utf-8') as f:
    content = f.read()

# Role replacements
content = content.replace('Vendedor', 'Bodeguero')
content = content.replace('vendedor', 'bodeguero')
content = content.replace('VENDEDORES', 'BODEGUEROS')
content = content.replace('SellerHomeScreen', 'BodegueroHomeScreen')

# States list replacement
old_states = '''Estados disponibles:
- 📝 Creado
- ✅ Confirmado
- 🧾 Facturado
- 📦 Separado
- 🚚 Despachado
- 🛣️ En Camino
- ✨ Entregado
- ❌ Cancelado'''

new_states = '''Estados disponibles:
- 🔵 Recibido
- 🟠 En Proceso
- 🚚 Entregado a Transportadora
- 🟣 En Tránsito
- ✨ Entregado al Cliente'''
content = content.replace(old_states, new_states)

# Tracking number replacement
old_tracking = '''**[IMAGEN: Campo "Número de Guía" con ejemplo]**

**Paso 4:** (Opcional) Ingresa el **número de guía** de la transportadora'''

new_tracking = '''**[IMAGEN: Campo "Número de Guía" con ejemplo]**

**Paso 4:** Ingresa el **número de guía** de la transportadora (Obligatorio a partir de "Entregado a Transportadora")'''
content = content.replace(old_tracking, new_tracking)

# Transporter replacement
old_transporter = '''**Paso 5:** (Opcional) Selecciona la **transportadora**:
- Copetran
- Transmoralar
- Cootransmagdalena'''

new_transporter = '''**Paso 5:** Selecciona la **transportadora**:
- Copetran
- Trasmoralar
- Cotrasmagdalena
(Obligatorio a partir de "Entregado a Transportadora")'''
content = content.replace(old_transporter, new_transporter)

# QR replacement
old_qr = '''**Paso 7:** El sistema genera automáticamente un **código QR único** para este pedido

Este código es el que el cliente escaneará al recibir el paquete.'''

new_qr = '''**Paso 7:** El sistema genera **AUTOMÁTICAMENTE** un código QR único para este pedido (ej. `bucaclinicos_QR_0001`).
*⚠️ NO debes ingresar este código manualmente. El sistema se encarga de todo.*

El cliente DEBE escanear este código QR al recibir el paquete físico para confirmar la entrega.'''
content = content.replace(old_qr, new_qr)

# Admin states mapping replacement
old_admin_states = '''Los estados se mapean según el backend:
- **Nuevos**: `pendiente`, `recibido`
- **En Proceso**: `en_proceso`, `facturado`
- **En Camino**: `entregado_transportadora`, `en_transito`
- **Entregados**: `entregado_cliente`, `confirmado_qr`'''

new_admin_states = '''Los estados del sistema son:
- **Nuevos**: `recibido`
- **En Proceso**: `en_proceso`
- **En Camino**: `entregado_transportadora`, `en_transito`
- **Entregados**: `entregado_cliente`'''
content = content.replace(old_admin_states, new_admin_states)

with open(file_path, 'w', encoding='utf-8') as f:
    f.write(content)
print('File updated successfully.')
