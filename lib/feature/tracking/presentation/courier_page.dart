
import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class CourierPage extends StatefulWidget {
  final SupabaseClient client;

  const CourierPage({
    super.key,
    required this.client,
  });

  @override
  State<CourierPage> createState() => _CourierPageState();
}

class _CourierPageState extends State<CourierPage> {
  late Future<List<Map<String, dynamic>>> ordersFuture;
  bool busy = false;
  String? message;
  bool messageIsError = false;

  @override
  void initState() {
    super.initState();
    ordersFuture = loadOrders();
  }

  Future<List<Map<String, dynamic>>> loadOrders() async {
    final user = widget.client.auth.currentUser;

    if (user == null) {
      throw Exception('Sessão encerrada. Entre novamente.');
    }

    final available = await widget.client
        .from('orders')
        .select()
        .eq('status', 'pending')
        .filter('courier_id', 'is', null)
        .order('created_at');

    final assigned = await widget.client
        .from('orders')
        .select()
        .eq('courier_id', user.id)
        .inFilter(
          'status',
          ['accepted', 'preparing', 'on_the_way'],
        )
        .order('created_at');

    final combined = <Map<String, dynamic>>[
      ...List<Map<String, dynamic>>.from(available),
      ...List<Map<String, dynamic>>.from(assigned),
    ];

    return combined;
  }

  void refreshOrders() {
    setState(() {
      ordersFuture = loadOrders();
    });
  }

  Future<void> runAction(
    Future<void> Function() action,
    String successMessage,
  ) async {
    setState(() {
      busy = true;
      message = null;
    });

    try {
      await action();

      if (!mounted) return;

      setState(() {
        message = successMessage;
        messageIsError = false;
        ordersFuture = loadOrders();
      });
    } on PostgrestException catch (e) {
      if (!mounted) return;

      setState(() {
        message = e.message;
        messageIsError = true;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        message = 'Não foi possível concluir a ação: $e';
        messageIsError = true;
      });
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  Future<void> acceptOrder(String id) async {
    await runAction(() async {
      await widget.client.rpc(
        'accept_order',
        params: {'p_order_id': id},
      );
    }, 'Entrega aceita!');
  }

  Future<void> updateStatus(
    String id,
    String status,
    String label,
  ) async {
    await runAction(() async {
      await widget.client.rpc(
        'update_my_delivery_status',
        params: {
          'p_order_id': id,
          'p_new_status': status,
        },
      );
    }, 'Status atualizado: $label');
  }

  String statusLabel(String status) {
    switch (status) {
      case 'pending':
        return 'Disponível';
      case 'accepted':
        return 'Aceito';
      case 'preparing':
        return 'Em preparação';
      case 'on_the_way':
        return 'A caminho';
      case 'delivered':
        return 'Entregue';
      case 'cancelled':
        return 'Cancelado';
      default:
        return status;
    }
  }

  Widget actionButton({
    required String label,
    required IconData icon,
    required VoidCallback onPressed,
  }) {
    return FilledButton.icon(
      onPressed: busy ? null : onPressed,
      icon: Icon(icon),
      label: Text(label),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Área do motoboy'),
        actions: [
          IconButton(
            tooltip: 'Atualizar pedidos',
            onPressed: refreshOrders,
            icon: const Icon(Icons.refresh),
          ),
          IconButton(
            tooltip: 'Sair',
            onPressed: () => widget.client.auth.signOut(),
            icon: const Icon(Icons.logout),
          ),
        ],
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 850),
          child: FutureBuilder<List<Map<String, dynamic>>>(
            future: ordersFuture,
            builder: (context, snapshot) {
              if (snapshot.connectionState ==
                  ConnectionState.waiting) {
                return const Center(
                  child: CircularProgressIndicator(),
                );
              }

              if (snapshot.hasError) {
                return Center(
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Text(
                      'Erro ao carregar entregas: ${snapshot.error}',
                    ),
                  ),
                );
              }

              final orders = snapshot.data ?? [];

              return ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  Text(
                    'Minhas entregas',
                    style: Theme.of(context).textTheme.headlineSmall,
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'Aceite pedidos disponíveis e atualize o andamento '
                    'conforme a entrega avança.',
                  ),
                  if (message != null) ...[
                    const SizedBox(height: 12),
                    Text(
                      message!,
                      style: TextStyle(
                        color: messageIsError
                            ? Colors.red
                            : Colors.green,
                      ),
                    ),
                  ],
                  if (busy) ...[
                    const SizedBox(height: 8),
                    const LinearProgressIndicator(),
                  ],
                  const SizedBox(height: 16),
                  if (orders.isEmpty)
                    const Card(
                      child: Padding(
                        padding: EdgeInsets.all(24),
                        child: Text(
                          'Nenhuma entrega disponível no momento.',
                          textAlign: TextAlign.center,
                        ),
                      ),
                    ),
                  ...orders.map((order) {
                    final id = order['id'] as String;
                    final status = order['status'] as String;
                    final courierId = order['courier_id'];
                    final isAssigned =
                        courierId ==
                        widget.client.auth.currentUser?.id;

                    return Card(
                      margin: const EdgeInsets.only(bottom: 12),
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment:
                              CrossAxisAlignment.start,
                          children: [
                            Text(
                              '${order['product_name']} '
                              '× ${order['quantity']}',
                              style: Theme.of(context)
                                  .textTheme
                                  .titleMedium,
                            ),
                            const SizedBox(height: 8),
                            Text(
                              'Endereço: ${order['delivery_address']}',
                            ),
                            if (order['notes'] != null &&
                                (order['notes'] as String)
                                    .isNotEmpty)
                              Text('Observações: ${order['notes']}'),
                            const SizedBox(height: 8),
                            Text('Status: ${statusLabel(status)}'),
                            const SizedBox(height: 12),
                            if (!isAssigned && status == 'pending')
                              actionButton(
                                label: 'Aceitar entrega',
                                icon: Icons.check_circle_outline,
                                onPressed: () => acceptOrder(id),
                              ),
                            if (isAssigned && status == 'accepted')
                              actionButton(
                                label: 'Iniciar preparação',
                                icon: Icons.inventory_2_outlined,
                                onPressed: () => updateStatus(
                                  id,
                                  'preparing',
                                  'Em preparação',
                                ),
                              ),
                            if (isAssigned && status == 'preparing')
                              actionButton(
                                label: 'Saiu para entrega',
                                icon: Icons.delivery_dining,
                                onPressed: () => updateStatus(
                                  id,
                                  'on_the_way',
                                  'A caminho',
                                ),
                              ),
                            if (isAssigned && status == 'on_the_way')
                              actionButton(
                                label: 'Confirmar entrega',
                                icon: Icons.task_alt,
                                onPressed: () => updateStatus(
                                  id,
                                  'delivered',
                                  'Entregue',
                                ),
                              ),
                          ],
                        ),
                      ),
                    );
                  }),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}
