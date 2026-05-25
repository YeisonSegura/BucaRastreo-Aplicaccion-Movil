import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'constants.dart';
import 'models.dart';

// ============================================================================
// PANTALLA DE GESTIÓN DE CHAT PARA ADMIN
// Lista de conversaciones con clientes
// ============================================================================

class AdminChatManagementScreen extends StatefulWidget {
  final Usuario usuario;
  const AdminChatManagementScreen({required this.usuario, super.key});

  @override
  State<AdminChatManagementScreen> createState() =>
      _AdminChatManagementScreenState();
}

class _AdminChatManagementScreenState extends State<AdminChatManagementScreen> {
  List<ChatConversation> _conversations = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadConversations();
  }

  Future<void> _loadConversations() async {
    setState(() => _isLoading = true);

    // TODO: Implementar endpoint para cargar conversaciones
    // Por ahora, datos de ejemplo
    await Future.delayed(const Duration(seconds: 1));

    setState(() {
      _conversations = [
        ChatConversation(
          clienteId: 1,
          clienteNombre: 'Juan Pérez',
          ultimoMensaje: '¿Cuándo llega mi pedido?',
          fechaUltimoMensaje: DateTime.now().subtract(
            const Duration(minutes: 15),
          ),
          mensajesNoLeidos: 2,
          pedidoAsociado: '#123',
        ),
        ChatConversation(
          clienteId: 2,
          clienteNombre: 'María García',
          ultimoMensaje: 'Gracias por la ayuda',
          fechaUltimoMensaje: DateTime.now().subtract(const Duration(hours: 2)),
          mensajesNoLeidos: 0,
          pedidoAsociado: '#124',
        ),
        ChatConversation(
          clienteId: 3,
          clienteNombre: 'Carlos Rodríguez',
          ultimoMensaje: 'Necesito cambiar la dirección',
          fechaUltimoMensaje: DateTime.now().subtract(const Duration(days: 1)),
          mensajesNoLeidos: 1,
          pedidoAsociado: '#125',
        ),
      ];
      _isLoading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: AppBar(
        title: const Text('Conversaciones de Soporte'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _loadConversations,
            tooltip: 'Actualizar',
          ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _conversations.isEmpty
          ? _buildEmptyState()
          : RefreshIndicator(
              onRefresh: _loadConversations,
              child: ListView.builder(
                padding: const EdgeInsets.all(8),
                itemCount: _conversations.length,
                itemBuilder: (context, index) {
                  final conversation = _conversations[index];
                  return _ConversationTile(
                    conversation: conversation,
                    onTap: () => _openChat(conversation),
                  );
                },
              ),
            ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.chat_bubble_outline,
            size: 80,
            color: Theme.of(context).textTheme.bodySmall?.color,
          ),
          const SizedBox(height: 16),
          Text(
            'No hay conversaciones activas',
            style: TextStyle(
              fontSize: 18,
              color: Theme.of(context).textTheme.bodyMedium?.color,
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Las conversaciones aparecerán aquí cuando\nlos clientes escriban mensajes',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 14,
              color: Theme.of(context).textTheme.bodySmall?.color,
            ),
          ),
        ],
      ),
    );
  }

  void _openChat(ChatConversation conversation) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => AdminChatScreen(
          usuario: widget.usuario,
          clienteId: conversation.clienteId,
          clienteNombre: conversation.clienteNombre,
        ),
      ),
    ).then((_) => _loadConversations());
  }
}

// ============================================================================
// WIDGET: TILE DE CONVERSACIÓN
// ============================================================================

class _ConversationTile extends StatelessWidget {
  final ChatConversation conversation;
  final VoidCallback onTap;

  const _ConversationTile({required this.conversation, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final hasUnread = conversation.mensajesNoLeidos > 0;

    return Card(
      margin: const EdgeInsets.symmetric(vertical: 4, horizontal: 8),
      elevation: hasUnread ? 2 : 1,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: hasUnread
            ? BorderSide(color: primaryColor.withValues(alpha: 0.3), width: 1)
            : BorderSide.none,
      ),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        leading: Stack(
          children: [
            CircleAvatar(
              radius: 28,
              backgroundColor: primaryColor.withValues(alpha: 0.1),
              child: Text(
                conversation.clienteNombre[0].toUpperCase(),
                style: TextStyle(
                  color: primaryColor,
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            if (hasUnread)
              Positioned(
                right: 0,
                top: 0,
                child: Container(
                  padding: const EdgeInsets.all(4),
                  decoration: BoxDecoration(
                    color: dangerColor,
                    shape: BoxShape.circle,
                    border: Border.all(color: Colors.white, width: 2),
                  ),
                  constraints: const BoxConstraints(
                    minWidth: 20,
                    minHeight: 20,
                  ),
                  child: Text(
                    conversation.mensajesNoLeidos.toString(),
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 10,
                      fontWeight: FontWeight.bold,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ),
              ),
          ],
        ),
        title: Row(
          children: [
            Expanded(
              child: Text(
                conversation.clienteNombre,
                style: TextStyle(
                  fontWeight: hasUnread ? FontWeight.bold : FontWeight.w600,
                  fontSize: 16,
                ),
                overflow: TextOverflow.ellipsis,
              ),
            ),
            if (conversation.pedidoAsociado != null)
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: Colors.blue.shade50,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  conversation.pedidoAsociado!,
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    color: Colors.blue.shade700,
                  ),
                ),
              ),
          ],
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 4),
            Text(
              conversation.ultimoMensaje,
              style: TextStyle(
                color: Theme.of(context).textTheme.bodyLarge?.color,
                fontWeight: hasUnread ? FontWeight.w500 : FontWeight.normal,
                fontSize: 14,
              ),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
            const SizedBox(height: 4),
            Text(
              _formatTime(conversation.fechaUltimoMensaje),
              style: TextStyle(
                fontSize: 12,
                color: hasUnread
                    ? primaryColor
                    : Theme.of(context).textTheme.bodySmall?.color,
                fontWeight: hasUnread ? FontWeight.w600 : FontWeight.normal,
              ),
            ),
          ],
        ),
        trailing: Icon(
          Icons.chevron_right,
          color: hasUnread
              ? primaryColor
              : Theme.of(context).textTheme.bodySmall?.color,
        ),
        onTap: onTap,
        isThreeLine: true,
      ),
    );
  }

  String _formatTime(DateTime dateTime) {
    final now = DateTime.now();
    final difference = now.difference(dateTime);

    if (difference.inMinutes < 60) {
      return 'Hace ${difference.inMinutes} min';
    } else if (difference.inHours < 24) {
      return 'Hace ${difference.inHours} h';
    } else if (difference.inDays == 1) {
      return 'Ayer';
    } else if (difference.inDays < 7) {
      return 'Hace ${difference.inDays} días';
    } else {
      return DateFormat('dd/MM/yy').format(dateTime);
    }
  }
}

// ============================================================================
// PANTALLA DE CHAT INDIVIDUAL (ADMIN RESPONDIENDO A CLIENTE)
// ============================================================================

class AdminChatScreen extends StatefulWidget {
  final Usuario usuario;
  final int clienteId;
  final String clienteNombre;

  const AdminChatScreen({
    required this.usuario,
    required this.clienteId,
    required this.clienteNombre,
    super.key,
  });

  @override
  State<AdminChatScreen> createState() => _AdminChatScreenState();
}

class _AdminChatScreenState extends State<AdminChatScreen> {
  final TextEditingController _messageController = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  List<ChatMessage> _messages = [];
  bool _isLoading = true;
  bool _isSending = false;

  @override
  void initState() {
    super.initState();
    _loadMessages();
  }

  @override
  void dispose() {
    _messageController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  Future<void> _loadMessages() async {
    setState(() => _isLoading = true);

    // TODO: Implementar endpoint para cargar mensajes del chat con el cliente específico
    // Por ahora, datos de ejemplo
    await Future.delayed(const Duration(seconds: 1));

    setState(() {
      _messages = [
        ChatMessage(
          id: 1,
          mensaje: '¿Cuándo llega mi pedido #${widget.clienteId}23?',
          esAdmin: false,
          fechaCreacion: DateTime.now().subtract(const Duration(minutes: 20)),
          nombreRemitente: widget.clienteNombre,
        ),
        ChatMessage(
          id: 2,
          mensaje: 'Lo verifiqué y llega mañana',
          esAdmin: true,
          fechaCreacion: DateTime.now().subtract(const Duration(minutes: 18)),
          nombreRemitente: widget.usuario.nombres,
        ),
        ChatMessage(
          id: 3,
          mensaje: '¿A qué hora aproximadamente?',
          esAdmin: false,
          fechaCreacion: DateTime.now().subtract(const Duration(minutes: 15)),
          nombreRemitente: widget.clienteNombre,
        ),
      ];
      _isLoading = false;
    });

    _scrollToBottom();
  }

  Future<void> _sendMessage() async {
    if (_messageController.text.trim().isEmpty || _isSending) return;

    final messageText = _messageController.text.trim();
    _messageController.clear();

    setState(() => _isSending = true);

    // TODO: Implementar endpoint para enviar mensaje como admin
    await Future.delayed(const Duration(milliseconds: 500));

    setState(() {
      _messages.add(
        ChatMessage(
          id: _messages.length + 1,
          mensaje: messageText,
          esAdmin: true,
          fechaCreacion: DateTime.now(),
          nombreRemitente: widget.usuario.nombres,
        ),
      );
      _isSending = false;
    });

    _scrollToBottom();
  }

  void _scrollToBottom() {
    Future.delayed(const Duration(milliseconds: 100), () {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(widget.clienteNombre),
            Text(
              'ID Cliente: ${widget.clienteId}',
              style: TextStyle(
                fontSize: 12,
                color: Colors.white.withValues(alpha: 0.9),
                fontWeight: FontWeight.normal,
              ),
            ),
          ],
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _loadMessages,
            tooltip: 'Actualizar mensajes',
          ),
        ],
      ),
      body: Column(
        children: [
          // Banner informativo para admin
          Container(
            padding: const EdgeInsets.all(12),
            color: successColor.withValues(alpha: 0.1),
            child: Row(
              children: [
                Icon(Icons.admin_panel_settings, color: successColor, size: 20),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'Estás respondiendo como administrador',
                    style: TextStyle(
                      fontSize: 12,
                      color: Theme.of(context).textTheme.bodyMedium?.color,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
              ],
            ),
          ),

          // Lista de mensajes
          Expanded(
            child: _isLoading
                ? const Center(child: CircularProgressIndicator())
                : ListView.builder(
                    controller: _scrollController,
                    padding: const EdgeInsets.all(16),
                    itemCount: _messages.length,
                    itemBuilder: (context, index) {
                      final message = _messages[index];
                      return _MessageBubble(
                        message: message,
                        isCurrentUser: message.esAdmin,
                      );
                    },
                  ),
          ),

          // Input de mensaje
          Container(
            decoration: BoxDecoration(
              color: Theme.of(context).scaffoldBackgroundColor,
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.05),
                  blurRadius: 10,
                  offset: const Offset(0, -2),
                ),
              ],
            ),
            padding: const EdgeInsets.all(12),
            child: SafeArea(
              child: Row(
                children: [
                  Expanded(
                    child: Container(
                      decoration: BoxDecoration(
                        color: Theme.of(context).cardColor,
                        borderRadius: BorderRadius.circular(24),
                      ),
                      child: TextField(
                        controller: _messageController,
                        decoration: const InputDecoration(
                          hintText: 'Escribe tu respuesta...',
                          border: InputBorder.none,
                          contentPadding: EdgeInsets.symmetric(
                            horizontal: 20,
                            vertical: 12,
                          ),
                        ),
                        maxLines: null,
                        textCapitalization: TextCapitalization.sentences,
                        onSubmitted: (_) => _sendMessage(),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Container(
                    decoration: BoxDecoration(
                      color: successColor,
                      shape: BoxShape.circle,
                    ),
                    child: IconButton(
                      icon: _isSending
                          ? const SizedBox(
                              width: 20,
                              height: 20,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                valueColor: AlwaysStoppedAnimation<Color>(
                                  Colors.white,
                                ),
                              ),
                            )
                          : const Icon(Icons.send, color: Colors.white),
                      onPressed: _isSending ? null : _sendMessage,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ============================================================================
// WIDGET: BURBUJA DE MENSAJE (Reusable)
// ============================================================================

class _MessageBubble extends StatelessWidget {
  final ChatMessage message;
  final bool isCurrentUser;

  const _MessageBubble({required this.message, required this.isCurrentUser});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        mainAxisAlignment: isCurrentUser
            ? MainAxisAlignment.end
            : MainAxisAlignment.start,
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          if (!isCurrentUser) ...[
            CircleAvatar(
              radius: 16,
              backgroundColor: primaryColor.withValues(alpha: 0.2),
              child: Text(
                message.nombreRemitente[0].toUpperCase(),
                style: TextStyle(
                  color: primaryColor,
                  fontWeight: FontWeight.bold,
                  fontSize: 14,
                ),
              ),
            ),
            const SizedBox(width: 8),
          ],
          Flexible(
            child: Column(
              crossAxisAlignment: isCurrentUser
                  ? CrossAxisAlignment.end
                  : CrossAxisAlignment.start,
              children: [
                if (!isCurrentUser)
                  Padding(
                    padding: const EdgeInsets.only(left: 12, bottom: 4),
                    child: Text(
                      message.nombreRemitente,
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: Theme.of(context).textTheme.bodyMedium?.color,
                      ),
                    ),
                  ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 12,
                  ),
                  decoration: BoxDecoration(
                    color: isCurrentUser
                        ? successColor
                        : Theme.of(context).cardColor,
                    borderRadius: BorderRadius.only(
                      topLeft: const Radius.circular(20),
                      topRight: const Radius.circular(20),
                      bottomLeft: Radius.circular(isCurrentUser ? 20 : 4),
                      bottomRight: Radius.circular(isCurrentUser ? 4 : 20),
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.05),
                        blurRadius: 5,
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                  child: Text(
                    message.mensaje,
                    style: TextStyle(
                      color: isCurrentUser
                          ? Colors.white
                          : Theme.of(context).textTheme.bodyLarge?.color,
                      fontSize: 15,
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.only(top: 4, left: 12, right: 12),
                  child: Text(
                    _formatTime(message.fechaCreacion),
                    style: TextStyle(
                      fontSize: 11,
                      color: Theme.of(context).textTheme.bodySmall?.color,
                    ),
                  ),
                ),
              ],
            ),
          ),
          if (isCurrentUser) const SizedBox(width: 8),
        ],
      ),
    );
  }

  String _formatTime(DateTime dateTime) {
    final now = DateTime.now();
    final difference = now.difference(dateTime);

    if (difference.inDays == 0) {
      return DateFormat('HH:mm').format(dateTime);
    } else if (difference.inDays == 1) {
      return 'Ayer ${DateFormat('HH:mm').format(dateTime)}';
    } else if (difference.inDays < 7) {
      return DateFormat('EEE HH:mm').format(dateTime);
    } else {
      return DateFormat('dd/MM/yy').format(dateTime);
    }
  }
}

// ============================================================================
// MODELOS
// ============================================================================

class ChatConversation {
  final int clienteId;
  final String clienteNombre;
  final String ultimoMensaje;
  final DateTime fechaUltimoMensaje;
  final int mensajesNoLeidos;
  final String? pedidoAsociado;

  ChatConversation({
    required this.clienteId,
    required this.clienteNombre,
    required this.ultimoMensaje,
    required this.fechaUltimoMensaje,
    required this.mensajesNoLeidos,
    this.pedidoAsociado,
  });

  factory ChatConversation.fromJson(Map<String, dynamic> json) {
    return ChatConversation(
      clienteId: json['cliente_id'],
      clienteNombre: json['cliente_nombre'],
      ultimoMensaje: json['ultimo_mensaje'],
      fechaUltimoMensaje: DateTime.parse(json['fecha_ultimo_mensaje']),
      mensajesNoLeidos: json['mensajes_no_leidos'] ?? 0,
      pedidoAsociado: json['pedido_asociado'],
    );
  }
}

class ChatMessage {
  final int id;
  final String mensaje;
  final bool esAdmin;
  final DateTime fechaCreacion;
  final String nombreRemitente;

  ChatMessage({
    required this.id,
    required this.mensaje,
    required this.esAdmin,
    required this.fechaCreacion,
    required this.nombreRemitente,
  });

  factory ChatMessage.fromJson(Map<String, dynamic> json) {
    return ChatMessage(
      id: json['id'],
      mensaje: json['mensaje'],
      esAdmin: json['es_admin'] ?? false,
      fechaCreacion: DateTime.parse(json['fecha_creacion']),
      nombreRemitente: json['nombre_remitente'] ?? 'Usuario',
    );
  }
}
