
import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class StaffManagementPage extends StatefulWidget {
  final SupabaseClient client;

  const StaffManagementPage({
    super.key,
    required this.client,
  });

  @override
  State<StaffManagementPage> createState() =>
      _StaffManagementPageState();
}

class _StaffManagementPageState
    extends State<StaffManagementPage> {
  late Future<List<Map<String, dynamic>>> profilesFuture;
  String? errorMessage;
  bool updating = false;

  @override
  void initState() {
    super.initState();
    profilesFuture = loadProfiles();
  }

  Future<List<Map<String, dynamic>>> loadProfiles() async {
    final result = await widget.client
        .from('profiles')
        .select('id, full_name, email, phone, role')
        .order('full_name');

    return List<Map<String, dynamic>>.from(result);
  }

  void refresh() {
    setState(() {
      errorMessage = null;
      profilesFuture = loadProfiles();
    });
  }

  Future<void> changeRole(
    Map<String, dynamic> profile,
    String newRole,
  ) async {
    final userId = widget.client.auth.currentUser?.id;

    // Evita que o administrador se remova da gestão
    // acidentalmente pela própria tela.
    if (profile['id'] == userId) {
      setState(() {
        errorMessage =
            'Para alterar sua própria função, use um procedimento administrativo seguro.';
      });
      refresh();
      return;
    }

    setState(() {
      updating = true;
      errorMessage = null;
    });

    try {
      await widget.client
          .from('profiles')
          .update({'role': newRole})
          .eq('id', profile['id']);

      refresh();
    } on PostgrestException catch (e) {
      setState(() {
        errorMessage = 'Não foi possível atualizar: ${e.message}';
      });
    } catch (e) {
      setState(() {
        errorMessage = 'Erro inesperado: $e';
      });
    } finally {
      if (mounted) {
        setState(() => updating = false);
      }
    }
  }

  String roleLabel(String role) {
    switch (role) {
      case 'admin':
        return 'Administrador';
      case 'courier':
        return 'Motoboy';
      default:
        return 'Cliente';
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Gestão da equipe'),
        actions: [
          IconButton(
            tooltip: 'Atualizar lista',
            onPressed: refresh,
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
          constraints: const BoxConstraints(maxWidth: 900),
          child: FutureBuilder<List<Map<String, dynamic>>>(
            future: profilesFuture,
            builder: (context, snapshot) {
              if (snapshot.connectionState ==
                  ConnectionState.waiting) {
                return const Center(
                  child: CircularProgressIndicator(),
                );
              }

              if (snapshot.hasError) {
                return Padding(
                  padding: const EdgeInsets.all(24),
                  child: Text(
                    'Erro ao carregar usuários: ${snapshot.error}',
                  ),
                );
              }

              final profiles = snapshot.data ?? [];

              return ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  Text(
                    'Funcionários e clientes',
                    style: Theme.of(context).textTheme.headlineSmall,
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'Cadastre usuários pelo fluxo normal do aplicativo '
                    'e altere a função dos usuários autorizados aqui.',
                  ),
                  if (errorMessage != null) ...[
                    const SizedBox(height: 12),
                    Text(
                      errorMessage!,
                      style: const TextStyle(color: Colors.red),
                    ),
                  ],
                  if (updating) ...[
                    const SizedBox(height: 8),
                    const LinearProgressIndicator(),
                  ],
                  const SizedBox(height: 16),
                  if (profiles.isEmpty)
                    const Text('Nenhum perfil encontrado.')
                  else
                    ...profiles.map((profile) {
                      final role =
                          profile['role'] as String? ?? 'customer';
                      final isCurrentUser =
                          profile['id'] ==
                          widget.client.auth.currentUser?.id;

                      return Card(
                        child: Padding(
                          padding: const EdgeInsets.all(12),
                          child: Column(
                            crossAxisAlignment:
                                CrossAxisAlignment.start,
                            children: [
                              ListTile(
                                contentPadding: EdgeInsets.zero,
                                leading: CircleAvatar(
                                  child: Icon(
                                    role == 'admin'
                                        ? Icons.admin_panel_settings
                                        : role == 'courier'
                                            ? Icons.delivery_dining
                                            : Icons.person,
                                  ),
                                ),
                                title: Text(
                                  (profile['full_name'] as String?)
                                              ?.trim()
                                              .isNotEmpty ==
                                          true
                                      ? profile['full_name'] as String
                                      : 'Sem nome cadastrado',
                                ),
                                subtitle: Text(
                                  [
                                    profile['email'] ??
                                        'E-mail indisponível',
                                    if (profile['phone'] != null &&
                                        (profile['phone'] as String)
                                            .isNotEmpty)
                                      profile['phone'],
                                    'Função: ${roleLabel(role)}',
                                    if (isCurrentUser)
                                      'Sua conta atual',
                                  ].join('\n'),
                                ),
                                isThreeLine: true,
                              ),
                              const SizedBox(height: 8),
                              DropdownButtonFormField<String>(
                                value: role,
                                decoration: const InputDecoration(
                                  labelText: 'Função do usuário',
                                ),
                                items: const [
                                  DropdownMenuItem(
                                    value: 'customer',
                                    child: Text('Cliente'),
                                  ),
                                  DropdownMenuItem(
                                    value: 'courier',
                                    child: Text('Motoboy'),
                                  ),
                                  DropdownMenuItem(
                                    value: 'admin',
                                    child: Text('Administrador'),
                                  ),
                                ],
                                onChanged:
                                    updating || isCurrentUser
                                        ? null
                                        : (newRole) {
                                            if (newRole != null &&
                                                newRole != role) {
                                              changeRole(
                                                profile,
                                                newRole,
                                              );
                                            }
                                          },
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
