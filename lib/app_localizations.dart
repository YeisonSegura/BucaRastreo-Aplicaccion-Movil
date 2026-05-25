import 'package:flutter/material.dart';

class AppLocalizations {
  final Locale locale;

  AppLocalizations(this.locale);

  static AppLocalizations? of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations);
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  static final Map<String, Map<String, String>> _localizedValues = {
    'es': {
      // Navegación Bottom Bar
      'home': 'Inicio',
      'management': 'Gestión',
      // 'create_order' ya existe arriba, evitar duplicado
      'activity': 'Actividad',
      'help': 'Ayuda',
      'settings': 'Ajustes',

      // Pantalla de Ajustes
      'search': 'Buscar',
      'settings_and_configuration': 'Ajustes y Configuración del Sistema',
      'notifications': 'Notificaciones',
      'notifications_menu': 'Menú de notificaciones',
      'language': 'Idioma',
      'language_settings': 'Configuración de idioma',
      'account': 'Cuenta',
      'my_profile': 'Mi Perfil',
      'view_edit_personal_info': 'Ver y editar información personal',
      'manage_account': 'Administrar cuenta',
      'manage_your_account': 'Administrar tu cuenta',
      'theme': 'Tema',
      'choose_theme': 'Elige tema',
      'log_out': 'Cerrar Sesión',

      // Notificaciones
      'manage_notifications': 'Gestiona tus notificaciones',
      'enable_disable_notifications':
          'Activa o desactiva las notificaciones que deseas recibir',
      'order_updates': 'Actualizaciones de pedidos',
      'receive_order_updates':
          'Recibe notificaciones cuando tu pedido cambie de estado',
      'promotions_offers': 'Promociones y ofertas',
      'receive_promotions':
          'Mantente informado sobre descuentos y ofertas especiales',
      'messages': 'Mensajes',
      'receive_support_messages': 'Notificaciones de mensajes de soporte',
      'reminders': 'Recordatorios',
      'receive_reminders': 'Recordatorios sobre entregas pendientes',

      // Idioma
      'select_language': 'Selecciona tu idioma',
      'choose_app_language': 'Elige el idioma de la aplicación',
      'language_changed': 'Idioma cambiado a',

      // Tema
      'app_appearance': 'Apariencia de la aplicación',
      'choose_app_theme': 'Elige cómo quieres ver la aplicación',
      'light': 'Claro',
      'dark': 'Oscuro',
      'system': 'Sistema',
      'theme_changed': 'Tema cambiado a',

      // Administrar Cuenta
      'account_management': 'Gestión de cuenta',
      'manage_account_settings': 'Administra la configuración de tu cuenta',
      'change_email': 'Cambiar correo electrónico',
      'phone_number': 'Número de teléfono',
      'not_registered': 'No registrado',
      'change_city': 'Cambiar ciudad',
      'danger_zone': 'Zona de peligro',
      'delete_account': 'Eliminar cuenta',
      'permanent_action': 'Esta acción es permanente',

      // Diálogos
      'new_email': 'Nuevo correo',
      'verification_code_sent':
          'Te enviaremos un código de verificación al nuevo correo',
      'cancel': 'Cancelar',
      'code_sent': 'Código de verificación enviado',
      'send_code': 'Enviar código',
      'change_phone': 'Cambiar teléfono',
      'new_number': 'Nuevo número',
      'number_updated': 'Número actualizado exitosamente',
      'save': 'Guardar',
      'city_changed': 'Ciudad cambiada a',
      'delete_account_confirm': '¿Eliminar cuenta?',
      'delete_warning':
          'Esta acción es permanente y no se puede deshacer. Se eliminarán todos tus datos y pedidos.',
      'contact_support':
          'Para eliminar tu cuenta, contacta a soporte@bucaclinicos.com',
      'delete': 'Eliminar',
      // Nuevas claves para pantallas que tenían textos hard-coded
      'hello': 'Hola',
      'create_order': 'Crear Pedido',
      'search_by_tracking': 'Buscar pedido por guía',
      'my_orders': 'Mis pedidos',
      'no_orders': 'No tienes pedidos registrados',
      'search_order': 'Buscar pedido',
      'today': 'Hoy',
      'day_ago': 'Hace 1 día',
      'days_ago': 'Hace {n} días',
      'no_notifications': 'No tienes notificaciones',
      'help_center': 'Centro de Ayuda (FAQs)',
      'terms_privacy': 'Condiciones y Política de Privacidad',
      'app_info': 'Info. de la aplicación',
      'view': 'Ver documento',
      // Generic UI
      'loading': 'Cargando...',
      'error': 'Error',
      'retry': 'Reintentar',
      'order': 'Pedido',
      'created': 'ha sido creado',
      'confirmed': 'confirmado',
      'preparing_shipment': 'Preparando tu envío',
      'verifying_inventory': 'Estamos verificando el inventario',
      'dispatched': 'Tu pedido ha sido despachado',
      'on_the_way': 'Tu pedido está en camino',
      'thank_you': '¡Gracias por tu compra!',
      'order_update': 'Actualización del pedido',
      'invoice': 'Factura',
      'origin_warehouse': 'Bodega Origen',
      // Order detail translations
      'order_detail_title': 'Detalle del Pedido',
      'additional_info': 'Información adicional',
      'tracking_number': 'N° Guía',
      'carrier': 'Transportadora',
      'current_status': 'Estado Actual',
      'remesa': 'Remesa',
      'reception_date': 'Fecha Recepción',
      'destination_city': 'Ciudad Destino',
      'arrival_date': 'Fecha Llegada',
      'delivery_place': 'Lugar Entrega',
      'consulting_info': 'Consultando información del pedido...',
      'no_data_found': 'No se encontró información para esta guía.',
      // Status labels
      'status_entregado': 'Entregado',
      'status_en_camino': 'En Camino',
      'status_despachado': 'Despachado',
      'status_creado': 'Creado',
      'status_confirmado': 'Confirmado',
      'status_facturado': 'Facturado',
      'status_separado': 'Separado',
      'status_cancelado': 'Cancelado',
      'change_password': 'Cambiar contraseña',
      'change_password_subtitle': 'Actualiza tu contraseña de acceso',
      'at_origin': 'en bodega de origen',
      'at_destination': 'llegó a bodega de destino',
      'order_summary': 'Resumen de Órdenes',
      'active_orders': 'Pedidos Activos',
      'no_active_orders': 'No hay pedidos activos',
      'new_orders': 'Nuevos',
      'in_process': 'En Proceso',
      'on_the_road': 'En Camino',
      'delivered': 'Entregados',
      'create_new_order': 'Crear Nuevo Pedido',
      'client_data': 'Datos del Cliente',
      'select_client': 'Seleccionar Cliente',
      'no_clients': 'No hay clientes disponibles',
      'delivery_address': 'Dirección de Entrega',
      'order_details': 'Detalles del Pedido',
      'order_link': 'Link del Pedido (PDF en Drive)',
      'order_note':
          'Nota: Por el momento no se manejan productos individuales. El link del pedido debe contener el detalle completo.',
      'creating_order': 'Creando pedido...',
      'order_created_success': 'Pedido creado exitosamente',
      'order_error':
          'Error al crear el pedido. Verifica que todos los datos sean correctos.',
      'address_required': 'Por favor ingrese la dirección de entrega',
      'assign_guide': 'Asignar Número de Guía',
      'assign_guide_subtitle': 'Asigna el número de guía a este pedido',
      'guide_number': 'Número de Guía',
      'guide_assigned': 'Guía asignada exitosamente',
      'select_carrier': 'Seleccionar transportadora',
      'save_guide': 'Guardar Guía',
      'confirm_delivery': 'Confirmar Recepción',
      'confirm_delivery_question': '¿Confirmás que recibiste este pedido?',
      'confirm_delivery_warning': 'Esta acción no se puede deshacer.',
      'delivery_confirmed': '¡Entrega confirmada!',
      'delivery_confirmed_msg': 'Has confirmado la recepción de tu pedido.',
      'bodeguero': 'Bodeguero',
    },
    'en': {
      // Navegación Bottom Bar
      'home': 'Home',
      'management': 'Management',
      // 'create_order' already present, avoid duplicate
      'activity': 'Activity',
      'help': 'Help',
      'settings': 'Settings',

      // Pantalla de Ajustes
      'search': 'Search',
      'settings_and_configuration': 'System Settings and Configuration',
      'notifications': 'Notifications',
      'notifications_menu': 'Notifications menu',
      'language': 'Language',
      'language_settings': 'Language settings',
      'account': 'Account',
      'my_profile': 'My Profile',
      'view_edit_personal_info': 'View and edit personal information',
      'manage_account': 'Manage account',
      'manage_your_account': 'Manage your account',
      'theme': 'Theme',
      'choose_theme': 'Choose theme',
      'log_out': 'Log Out',

      // Notificaciones
      'manage_notifications': 'Manage your notifications',
      'enable_disable_notifications':
          'Enable or disable the notifications you want to receive',
      'order_updates': 'Order updates',
      'receive_order_updates':
          'Receive notifications when your order status changes',
      'promotions_offers': 'Promotions and offers',
      'receive_promotions': 'Stay informed about discounts and special offers',
      'messages': 'Messages',
      'receive_support_messages': 'Support message notifications',
      'reminders': 'Reminders',
      'receive_reminders': 'Reminders about pending deliveries',

      // Idioma
      'select_language': 'Select your language',
      'choose_app_language': 'Choose the app language',
      'language_changed': 'Language changed to',

      // Tema
      'app_appearance': 'App appearance',
      'choose_app_theme': 'Choose how you want to see the app',
      'light': 'Light',
      'dark': 'Dark',
      'system': 'System',
      'theme_changed': 'Theme changed to',

      // Administrar Cuenta
      'account_management': 'Account management',
      'manage_account_settings': 'Manage your account settings',
      'change_email': 'Change email',
      'phone_number': 'Phone number',
      'not_registered': 'Not registered',
      'change_city': 'Change city',
      'danger_zone': 'Danger zone',
      'delete_account': 'Delete account',
      'permanent_action': 'This action is permanent',

      // Diálogos
      'new_email': 'New email',
      'verification_code_sent':
          'We will send a verification code to the new email',
      'cancel': 'Cancel',
      'code_sent': 'Verification code sent',
      'send_code': 'Send code',
      'change_phone': 'Change phone',
      'new_number': 'New number',
      'number_updated': 'Number updated successfully',
      'save': 'Save',
      'city_changed': 'City changed to',
      'delete_account_confirm': 'Delete account?',
      'delete_warning':
          'This action is permanent and cannot be undone. All your data and orders will be deleted.',
      'contact_support':
          'To delete your account, contact soporte@bucaclinicos.com',
      'delete': 'Delete',
      // New keys for previously hard-coded texts
      'hello': 'Hello',
      'create_order': 'Create Order',
      'search_by_tracking': 'Search order by tracking',
      'my_orders': 'My orders',
      'no_orders': 'You have no orders',
      'search_order': 'Search order',
      'today': 'Today',
      'day_ago': '1 day ago',
      'days_ago': '{n} days ago',
      'no_notifications': 'You have no notifications',
      'help_center': 'Help Center (FAQs)',
      'terms_privacy': 'Terms & Privacy Policy',
      'app_info': 'App information',
      'view': 'View document',
      // Generic UI
      'loading': 'Loading...',
      'error': 'Error',
      'retry': 'Retry',
      'order': 'Order',
      'created': 'has been created',
      'confirmed': 'confirmed',
      'preparing_shipment': 'Preparing your shipment',
      'verifying_inventory': 'Verifying inventory',
      'dispatched': 'Your order has been dispatched',
      'on_the_way': 'Your order is on the way',
      'thank_you': 'Thank you for your purchase!',
      'order_update': 'Order update',
      'invoice': 'Invoice',
      'origin_warehouse': 'Origin warehouse',
      // Order detail translations
      'order_detail_title': 'Order Detail',
      'additional_info': 'Additional information',
      'tracking_number': 'Tracking number',
      'carrier': 'Carrier',
      'current_status': 'Current status',
      'remesa': 'Remittance',
      'reception_date': 'Reception date',
      'destination_city': 'Destination city',
      'arrival_date': 'Arrival date',
      'delivery_place': 'Delivery place',
      'consulting_info': 'Consulting order info...',
      'no_data_found': 'No information found for this tracking number.',
      // Status labels
      'status_entregado': 'Delivered',
      'status_en_camino': 'On the way',
      'status_despachado': 'Dispatched',
      'status_creado': 'Created',
      'status_confirmado': 'Confirmed',
      'status_facturado': 'Invoiced',
      'status_separado': 'Picked/Separated',
      'status_cancelado': 'Canceled',
      'change_password': 'Change password',
      'change_password_subtitle': 'Update your access password',
      'at_origin': 'at origin warehouse',
      'at_destination': 'arrived at destination warehouse',
      'order_summary': 'Order Summary',
      'active_orders': 'Active Orders',
      'no_active_orders': 'No active orders',
      'new_orders': 'New',
      'in_process': 'In Process',
      'on_the_road': 'On the Way',
      'delivered': 'Delivered',
      'create_new_order': 'Create New Order',
      'client_data': 'Client Data',
      'select_client': 'Select Client',
      'no_clients': 'No clients available',
      'delivery_address': 'Delivery Address',
      'order_details': 'Order Details',
      'order_link': 'Order Link (PDF in Drive)',
      'order_note':
          'Note: Individual products are not managed at this time. The order link must contain the full details.',
      'creating_order': 'Creating order...',
      'order_created_success': 'Order created successfully',
      'order_error': 'Error creating order. Please verify all data is correct.',
      'address_required': 'Please enter the delivery address',
      'assign_guide': 'Assign Tracking Number',
      'assign_guide_subtitle': 'Assign the tracking number to this order',
      'guide_number': 'Tracking Number',
      'guide_assigned': 'Tracking number assigned successfully',
      'select_carrier': 'Select carrier',
      'save_guide': 'Save Tracking Number',
      'confirm_delivery': 'Confirm Receipt',
      'confirm_delivery_question': 'Do you confirm you received this order?',
      'confirm_delivery_warning': 'This action cannot be undone.',
      'delivery_confirmed': 'Delivery confirmed!',
      'delivery_confirmed_msg': 'You have confirmed receipt of your order.',
      'bodeguero': 'Warehouse Staff',
    },
  };

  String translate(String key) {
    return _localizedValues[locale.languageCode]![key] ?? key;
  }
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  bool isSupported(Locale locale) => ['es', 'en'].contains(locale.languageCode);

  @override
  Future<AppLocalizations> load(Locale locale) async {
    return AppLocalizations(locale);
  }

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}
