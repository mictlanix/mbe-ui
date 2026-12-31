
## 2026-07-18
- ~~Cambie en merge prod cards, y hacer más explicito que producto es el que queda. ~~
- Opción para desaparecer etiquetas descartadas
- ~~Crud etiquetas~~
- ~~Accion para capturar precio desde crud de productos~~
- ~~Exchange rate en productos~~

## 2026-07-28
- ~~Alta de cliente facil sin salir de la pantalla, y una vez dado de alta, que ya aparezca seleccionado~~
- Cuando un cliente tenga credito, que por default la forma de pago sea credito y restringir pago de contado
- ~~Seccion laterarl asegurar q sea touch friendly~~
- Prioridad normal por default
- ~~Tipo de cambio configurable por empresa~~
- ~~Inicio de caja~~

## 2026-08-02
- ~~Quitar restricción de plantas de producción~~
- ~~Filtrar Activo por defecto~~
- Operadores -> Agregar foto de licencia
- Vehiculos -> Agregar Foto de tarjeta de circulación
- ~~Renombrar Sitio de producción => Planta de producción~~
- ~~En formularios sencillos, cambiar navegación por drawers~~
- ¿Quitar catalogo Formas de Pago?
- ~~Mejorar UX de lista de precios, que sea lista de productos pivoted~~

## 2026-08-15
- ~~Alinear textfields de cantidad/ precio/ descuento/ impuesto.~~
- Incrementar Fontweight de importe
- Estados en una sola palabra (Venta, Cobro, Entrega, Finalizada)
- ~~Filtros de pantalla de punto de venta, alinearla con cruds (boton de filtros + drawer)~~
- ~~Configuraciones generales del sistema~~
  - ~~Formatos de fecha, montos, idioma de la aplicación~~
- ~~Configuraciones del usuario~~
  - ~~Tema de la aplicacion (light / dark)~~

## 2026-08-16
- ~~Falta botón para editar destinos (destination card)~~

## 2026-08-30
- Ajustes a ui de cruds:
  - ~~Habilitar filtro status=activo por defecto~~
  - ~~Corrección de márgenes/paddings horizontales de CatalogFilterBar~~
  - ~~Cambiar formularios sencillos a drawers:~~
    - ~~PriceLists~~
    - ~~Suppliers~~
    - ~~Labels~~
    - ~~Employees~~
    - ~~Customers~~
    - ~~Taxpayer recipients~~
    - ~~Expenses~~
    - ~~Vehicles~~
    - ~~Operators~~
    - ~~Warehouse~~
    - ~~Point of Sale~~
    - ~~Cash Drawer~~
    - ~~Payment Method?~~

  - ~~Esquinas redondeadas de DataTableView?~~
  - ~~Hairline borders en tablas?~~
  - ~~Hairline borders en cards de FacilityCard WarehouseChildRow PointSaleChildRow CashDrawerChildRow~~
  - ~~Que CRUD actualice DataTableView al realizar busqueda, aun cuando el filtro no haya cambiado~~

## 2026-09-01
Login:
  - ~~Requerir reinicio de password en primer login~~
  - ~~Requerir strong password~~

Clientes:
  - ~~Codigo de capura de cliente opcional y ubicarlo al final del form~~
  - ~~Quitar bool envio y req documento~~

POS Sales:
  - ~~Mostrar sin existenicias en almacen~~
  - ~~Permitir que puedan regresar si no se ha pagado~~
  - ~~Checar pasos de pos sale~~
  - ~~Por default, al agregar primer domicilio, se asigne toda la qty a éste~~

Pedidos:
  - ~~De pedidos, quitar publico en gral, y se debe de elegir el cliente~~
  - Quitar pago y agregar entrega obligatorio
  - Fecha de entrega
  - ~~Vendedor associado al cliente~~

lista de precios
  - ~~Mostrar dos decimales~~
  - No detecta submit

## 2026-09-02
Sales Orders:
  - Balance field shows on two places, on customer bar and order header panel. Remove the last one.
  - On Customer bar, change label 'Credit Line' to Payment terms
  - On Order header panel, remove payment terms.
  - On Order header panel, reorder the fields that show after expanding details as: 1. Priority, 2. Currency, 3. Exchange rate, 4. Tax ID, 5. Delivery details, 6. Contact, 7. Comment.
  - Move Order header panel, below customer bar.
  - From nav, move Sales Orders after Point of Sales
  - Improve design, too much wasted space within the text fields.
  - If a customer has a credit line, select it by default.

## 2026-10-02

Products catalog:
  - ~~Click to image should open an bigger image preview~~
  - ~~Add margins to images~~

Facilities
  -  ~~Replace `Sitio de Produccion` to `Planta``~~
  
Pos Sales
  - ~~Can't start a sale if there is no cash session. If session is expired, redirect to close it.~~
  - ~~Label filtering not working~~
  - ~~Warehouse selector not rendering correctly. Change to pop up~~
  - ~~Capture step shouldn't let continue if stock is insufficient~~
  - ~~Payment step's `Apply payment` isn't necessary, it should apply payment on type selection~~
  - ~~Payment of type cash should accept greater amount's than the charged, and show how much to give back.~~
  - Completed sale should show details (read only), but it's redirecting to payment

Customers
  - ~~Form is incomplete, missing addresses, contacts and taxpayers.~~

Login
  - ~~Change pwd should ask to confirm the new one~~
  
## 2026-10-18

Pos Sales
  - ~~Show stock from other facilities~~

## 2026-10-22
General
  - Text fields max size?


## 2026-12-29

campos de autocompletar

Clientes:

tipo de cliente
    persona -> nombre y apellidos + telefono obligatorios

- Deshabilitar convenios de proveedores


Formas de pago
    Precio  + 1.5%
    Comision sólo para Reporte 
    quitar formas de pago de infonavit



Cerrar sesion de punto de venta después de n minutos de inactividad
+ PIN

Timeout por perfil para requerir pin

filtro de vendedor se ve raro

empleados cambiar a perfilado + rol

rh enviará datos para alta de empleados
+ gafete


Sucursla
    Mensaje de recibo multilinea
    LOTE PREDETERMINADO?


Acordiones
Buscar en menu
5 o N opciones de menu mas recurrente y/o favoritas

cotizaciones:
    filtro de cliente muestra id al seleccionar uno
    agregar nuevo cliente pide código al principio y no al final
    COMENTARIOS MULTILINEA EN COTIZACIONES
    Pie de pagina de la cotizacion con datos de pago
    Revisar navegacion, ej back me mandó a busqueda avanzada
    Lista de cotizaciones no se actualizó
    Columna de vencimiento
    Templates de terminos y condiciones por producto y cada producto 
    Catalogo de terminos y condiciones
    Partidas no muestran imagenes?

    Implementar compartir para apps y web?


Busqueda de productos:
    opciones empieza, contiene o no contiene
    buscador de etiquetas
    una linea por letra

Cobro:
    loop de cobro

Entrega:
    Eliminar renglon en lugar de capturar 0

## 2026-12-30

Delivery Orders
  Agregar campo para liga de google maps +qr

  Aprobacion aparece conforme a configuracion de api

  Mejorar pantalla de itinerarios
  filtros rapidos para itinerarios de hoy, mañana...
  Itinerarios -> despachos

  pagos y verificacion de pago
    iconos en verde
    campo de referencia obligatorio

    participacion a tipo de cliente

    ocultar tasa