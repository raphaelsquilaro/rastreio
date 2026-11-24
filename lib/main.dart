import 'package:flutter/material.dart';
import 'package:rastreio_entregas/feature/tracking/presentation/courier_page.dart';
import 'package:rastreio_entregas/feature/tracking/presentation/staff_management_page.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

const supabaseUrl = 'https://fwtwaauhvsoiinanhcli.supabase.co';
const supabaseKey = 'sb_publishable_UVAQysCeD23QkortxyIR1A_OsEJfutM';

final supabase = Supabase.instance.client;

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Supabase.initialize(
    url: supabaseUrl,
    publishableKey: supabaseKey,
  );

  runApp(const EntregasApp());
}

class EntregasApp extends StatelessWidget {
  const EntregasApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Entregas App',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: Colors.green,
        ),
        useMaterial3: true,
        inputDecorationTheme: const InputDecorationTheme(
          border: OutlineInputBorder(),
        ),
      ),
      home: const AuthGate(),
    );
  }
}

class AuthGate extends StatelessWidget {
  const AuthGate({super.key});

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<AuthState>(
      stream: supabase.auth.onAuthStateChange,
      builder: (context, authSnapshot) {
        final session =
            authSnapshot.data?.session ?? supabase.auth.currentSession;

        if (session == null) {
          return const LoginPage();
        }

        if (session != null) {
          debugPrint('USUÁRIO LOGADO: ${session.user.id}');
          debugPrint('EMAIL LOGADO: ${session.user.email}');
        }

        return FutureBuilder<Map<String, dynamic>?>(
          future: supabase
              .from('profiles')
              .select('role')
              .eq('id', session.user.id)
              .maybeSingle(),
          builder: (context, profileSnapshot) {
            if (profileSnapshot.connectionState == ConnectionState.waiting) {
              return const Scaffold(
                body: Center(
                  child: CircularProgressIndicator(),
                ),
              );
            }

            if (profileSnapshot.hasError) {
              return Scaffold(
                body: Center(
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Text(
                          'Não foi possível carregar seu perfil.',
                        ),
                        const SizedBox(height: 12),
                        Text('${profileSnapshot.error}'),
                        const SizedBox(height: 12),
                        FilledButton(
                          onPressed: () => supabase.auth.signOut(),
                          child: const Text('Sair e entrar novamente'),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            }

            final profile = profileSnapshot.data;

            if (profile == null) {
              return const Scaffold(
                body: Center(
                  child: Text(
                    'Perfil não encontrado. '
                    'Verifique o cadastro no Supabase.',
                  ),
                ),
              );
            }

            final role = profile['role'] as String?;

            debugPrint('PAPEL RETORNADO PELO BANCO: $role');

            switch (role) {
              case 'admin':
                return StaffManagementPage(client: supabase);

              case 'courier':
                return CourierPage(client: supabase);

              case 'customer':
                return const OrdersPage();

              default:
                return const Scaffold(
                  body: Center(
                    child: Text('Função de usuário inválida.'),
                  ),
                );
            }
          },
        );
      },
    );
  }
}

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final nameController = TextEditingController();
  final emailController = TextEditingController();
  final passwordController = TextEditingController();

  bool registering = false;
  bool loading = false;
  String message = '';

  Future<void> submit() async {
    final email = emailController.text.trim();
    final password = passwordController.text;

    if (email.isEmpty || password.length < 6) {
      setState(() {
        message = 'Informe o e-mail e uma senha com pelo menos 6 caracteres.';
      });
      return;
    }

    setState(() {
      loading = true;
      message = '';
    });

    try {
      if (registering) {
        final name = nameController.text.trim();

        if (name.isEmpty) {
          setState(() => message = 'Informe seu nome.');
          return;
        }

        final response = await supabase.auth.signUp(
          email: email,
          password: password,
          data: {'full_name': name},
          emailRedirectTo: 'localhost:3000',
        );

        if (response.session == null) {
          setState(() {
            message = 'Cadastro iniciado! Confira seu e-mail para confirmar '
                'a conta e depois faça login.';
          });
        }
      } else {
        await supabase.auth.signInWithPassword(
          email: email,
          password: password,
        );
      }
    } on AuthException catch (e) {
      setState(() => message = e.message);
    } catch (e) {
      setState(() => message = 'Erro inesperado: $e');
    } finally {
      if (mounted) setState(() => loading = false);
    }
  }

  @override
  void dispose() {
    nameController.dispose();
    emailController.dispose();
    passwordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 420),
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Icon(
                  Icons.local_shipping_outlined,
                  size: 64,
                  color: Colors.green,
                ),
                const SizedBox(height: 16),
                Text(
                  registering ? 'Criar conta' : 'Entregas App',
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.headlineMedium,
                ),
                const SizedBox(height: 24),
                if (registering) ...[
                  TextField(
                    controller: nameController,
                    decoration: const InputDecoration(
                      labelText: 'Nome completo',
                    ),
                  ),
                  const SizedBox(height: 12),
                ],
                TextField(
                  controller: emailController,
                  keyboardType: TextInputType.emailAddress,
                  decoration: const InputDecoration(
                    labelText: 'E-mail',
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: passwordController,
                  obscureText: true,
                  decoration: const InputDecoration(
                    labelText: 'Senha',
                  ),
                  onSubmitted: (_) => loading ? null : submit(),
                ),
                const SizedBox(height: 16),
                if (message.isNotEmpty) ...[
                  Text(
                    message,
                    style: const TextStyle(color: Colors.red),
                  ),
                  const SizedBox(height: 12),
                ],
                FilledButton(
                  onPressed: loading ? null : submit,
                  child: loading
                      ? const CircularProgressIndicator()
                      : Text(registering ? 'Cadastrar' : 'Entrar'),
                ),
                TextButton(
                  onPressed: loading
                      ? null
                      : () => setState(() {
                            registering = !registering;
                            message = '';
                          }),
                  child: Text(
                    registering
                        ? 'Já tenho uma conta. Entrar'
                        : 'Ainda não tenho conta. Cadastrar',
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class OrdersPage extends StatefulWidget {
  const OrdersPage({super.key});

  @override
  State<OrdersPage> createState() => _OrdersPageState();
}

class _OrdersPageState extends State<OrdersPage> {
  final productController = TextEditingController();
  final quantityController = TextEditingController(text: '1');
  final addressController = TextEditingController();
  final notesController = TextEditingController();

  late Future<List<Map<String, dynamic>>> ordersFuture;
  bool saving = false;
  String message = '';

  @override
  void initState() {
    super.initState();
    ordersFuture = loadOrders();
  }

  Future<List<Map<String, dynamic>>> loadOrders() async {
    final data = await supabase
        .from('orders')
        .select()
        .order('created_at', ascending: false);

    return List<Map<String, dynamic>>.from(data);
  }

  void refreshOrders() {
    setState(() {
      ordersFuture = loadOrders();
    });
  }

  Future<void> createOrder() async {
    final product = productController.text.trim();
    final address = addressController.text.trim();
    final quantity = int.tryParse(quantityController.text);

    if (product.isEmpty ||
        address.isEmpty ||
        quantity == null ||
        quantity < 1) {
      setState(() {
        message = 'Preencha produto, endereço e quantidade válida.';
      });
      return;
    }

    final user = supabase.auth.currentUser;

    if (user == null) {
      setState(() => message = 'Faça login novamente.');
      return;
    }

    setState(() {
      saving = true;
      message = '';
    });

    try {
      await supabase.from('orders').insert({
        'customer_id': user.id,
        'product_name': product,
        'quantity': quantity,
        'delivery_address': address,
        'notes': notesController.text.trim().isEmpty
            ? null
            : notesController.text.trim(),
      });

      productController.clear();
      quantityController.text = '1';
      addressController.clear();
      notesController.clear();

      setState(() {
        message = 'Pedido criado com sucesso!';
        ordersFuture = loadOrders();
      });
    } on PostgrestException catch (e) {
      setState(() {
        message = 'Não foi possível criar o pedido: ${e.message}';
      });
    } catch (e) {
      setState(() => message = 'Erro inesperado: $e');
    } finally {
      if (mounted) setState(() => saving = false);
    }
  }

  String statusLabel(String status) {
    switch (status) {
      case 'pending':
        return 'Aguardando';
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

  @override
  void dispose() {
    productController.dispose();
    quantityController.dispose();
    addressController.dispose();
    notesController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final email = supabase.auth.currentUser?.email ?? '';

    return Scaffold(
      appBar: AppBar(
        title: const Text('Meus pedidos'),
        actions: [
          IconButton(
            tooltip: 'Atualizar',
            onPressed: refreshOrders,
            icon: const Icon(Icons.refresh),
          ),
          IconButton(
            tooltip: 'Sair',
            onPressed: () => supabase.auth.signOut(),
            icon: const Icon(Icons.logout),
          ),
        ],
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 700),
          child: ListView(
            padding: const EdgeInsets.all(20),
            children: [
              Text('Olá, $email'),
              const SizedBox(height: 20),
              Text(
                'Novo pedido',
                style: Theme.of(context).textTheme.titleLarge,
              ),
              const SizedBox(height: 12),
              TextField(
                controller: productController,
                decoration: const InputDecoration(
                  labelText: 'Produto (ex.: botijão de gás ou água)',
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: quantityController,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: 'Quantidade',
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: addressController,
                decoration: const InputDecoration(
                  labelText: 'Endereço de entrega',
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: notesController,
                decoration: const InputDecoration(
                  labelText: 'Observações (opcional)',
                ),
              ),
              const SizedBox(height: 12),
              FilledButton.icon(
                onPressed: saving ? null : createOrder,
                icon: const Icon(Icons.add_shopping_cart),
                label: Text(
                  saving ? 'Salvando...' : 'Criar pedido',
                ),
              ),
              if (message.isNotEmpty) ...[
                const SizedBox(height: 12),
                Text(message),
              ],
              const Divider(height: 36),
              Text(
                'Histórico de pedidos',
                style: Theme.of(context).textTheme.titleLarge,
              ),
              const SizedBox(height: 12),
              FutureBuilder<List<Map<String, dynamic>>>(
                future: ordersFuture,
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return const Center(
                      child: CircularProgressIndicator(),
                    );
                  }

                  if (snapshot.hasError) {
                    return Text(
                      'Erro ao carregar pedidos: ${snapshot.error}',
                    );
                  }

                  final orders = snapshot.data ?? [];

                  if (orders.isEmpty) {
                    return const Text(
                      'Você ainda não tem pedidos.',
                    );
                  }

                  return Column(
                    children: orders.map((order) {
                      return Card(
                        child: ListTile(
                          leading: const Icon(
                            Icons.local_shipping,
                            color: Colors.green,
                          ),
                          title: Text(
                            '${order['product_name']} '
                            '× ${order['quantity']}',
                          ),
                          subtitle: Text(
                            '${order['delivery_address']}\n'
                            'Status: ${statusLabel(order['status'] as String)}',
                          ),
                          isThreeLine: true,
                        ),
                      );
                    }).toList(),
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}
