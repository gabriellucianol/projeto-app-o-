import 'package:flutter/material.dart';

void main() {
  runApp(const OrganizaApp());
}

// ───────────────────────── Constantes ─────────────────────────

const Color roxo = Color(0xFF6B4FD8);
const Color amarelo = Color(0xFFFFB830);
const Color vermelho = Color(0xFFE24B4A);
const List<String> semana = ['Seg', 'Ter', 'Qua', 'Qui', 'Sex', 'Sáb', 'Dom'];

// ───────────────────────── Modelos ─────────────────────────

class Tarefa {
  String titulo;
  bool concluida;
  DateTime data;
  int minutos;

  Tarefa({
    required this.titulo,
    required this.data,
    required this.minutos,
    this.concluida = false,
  });
}

class Conta {
  String descricao;
  double valor;
  DateTime vencimento;
  bool paga;

  Conta({
    required this.descricao,
    required this.valor,
    required this.vencimento,
    this.paga = false,
  });

  bool get vencida => !paga && vencimento.isBefore(hoje());
}

// ───────────────────────── Dados do app ─────────────────────────

class Dados extends ChangeNotifier {
  final List<Tarefa> tarefas = [];
  final List<Conta> contas = [];
  bool escuro = false;

  void avisar() {
    notifyListeners();
  }
}

final Dados dados = Dados();

// ───────────────────────── Utilidades ─────────────────────────

DateTime soDia(DateTime d) {
  return DateTime(d.year, d.month, d.day);
}

DateTime hoje() {
  return soDia(DateTime.now());
}

bool mesmoDia(DateTime a, DateTime b) {
  return a.year == b.year && a.month == b.month && a.day == b.day;
}

String dois(int n) {
  return n.toString().padLeft(2, '0');
}

String fmtData(DateTime d) {
  return '${dois(d.day)}/${dois(d.month)}/${d.year}';
}

String fmtHora(int m) {
  return '${dois(m ~/ 60)}:${dois(m % 60)}';
}

String rotuloDia(DateTime d) {
  final h = hoje();
  if (mesmoDia(d, h)) return 'Hoje';
  if (mesmoDia(d, DateTime(h.year, h.month, h.day + 1))) return 'Amanhã';
  if (mesmoDia(d, DateTime(h.year, h.month, h.day - 1))) return 'Ontem';
  return semana[d.weekday - 1];
}

String fmtMoeda(double v) {
  final partes = v.toStringAsFixed(2).split('.');
  final inteiro = partes[0].replaceAllMapped(
    RegExp(r'\B(?=(\d{3})+(?!\d))'),
    (m) => '.',
  );
  return 'R\$ $inteiro,${partes[1]}';
}

// ───────────────────────── Cores (claro / escuro) ─────────────────────────

class Pal {
  final bool escuro;
  Pal(this.escuro);

  Color get fundo => escuro ? const Color(0xFF15121F) : const Color(0xFFFBF6F3);
  Color get barra => escuro ? const Color(0xFF2A2145) : const Color(0xFF5B43B5);
  Color get cartao => escuro ? const Color(0xFF211C33) : Colors.white;
  Color get texto => escuro ? const Color(0xFFF1EEFA) : const Color(0xFF26215C);
  Color get suave => escuro ? const Color(0xFFB5AFCB) : const Color(0xFF6B6785);
  Color get acento => escuro ? const Color(0xFFB7A6FF) : const Color(0xFF6B4FD8);
  Color get claro => escuro ? const Color(0xFF332A55) : const Color(0xFFE6DFFB);
  Color get borda => escuro ? const Color(0xFF3A3156) : const Color(0xFFE3DDF7);
  Color get laranja => escuro ? const Color(0xFFFAC775) : const Color(0xFFBA7517);
  Color get verde => escuro ? const Color(0xFF97C459) : const Color(0xFF3B6D11);
  Color get fundoPendente =>
      escuro ? const Color(0xFF4A3512) : const Color(0xFFFAEEDA);
  Color get textoPendente =>
      escuro ? const Color(0xFFFAC775) : const Color(0xFF633806);
  Color get fundoPaga =>
      escuro ? const Color(0xFF1F3A12) : const Color(0xFFEAF3DE);
  Color get textoPaga =>
      escuro ? const Color(0xFFC0DD97) : const Color(0xFF27500A);
}

Pal pal(BuildContext context) {
  return Pal(Theme.of(context).brightness == Brightness.dark);
}

BoxDecoration decCartao(Pal p) {
  return BoxDecoration(
    color: p.cartao,
    borderRadius: BorderRadius.circular(14),
    border: Border.all(color: p.borda),
  );
}

ThemeData criarTema(bool escuro) {
  final p = Pal(escuro);
  return ThemeData(
    brightness: escuro ? Brightness.dark : Brightness.light,
    primaryColor: roxo,
    scaffoldBackgroundColor: p.fundo,
    appBarTheme: AppBarTheme(
      backgroundColor: p.barra,
      foregroundColor: Colors.white,
      centerTitle: true,
    ),
  );
}

// ───────────────────────── App ─────────────────────────

class OrganizaApp extends StatelessWidget {
  const OrganizaApp({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: dados,
      builder: (context, child) {
        return MaterialApp(
          title: 'Organiza+',
          debugShowCheckedModeBanner: false,
          theme: criarTema(false),
          darkTheme: criarTema(true),
          themeMode: dados.escuro ? ThemeMode.dark : ThemeMode.light,
          home: const SplashPage(automatico: true),
        );
      },
    );
  }
}

// ───────────────────────── Componentes ─────────────────────────

class Marca extends StatelessWidget {
  final double tamanho;
  final Color cor;
  final Color corMais;

  const Marca({
    Key? key,
    required this.tamanho,
    required this.cor,
    required this.corMais,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Text.rich(
      TextSpan(
        children: [
          const TextSpan(text: 'Organiza'),
          TextSpan(text: '+', style: TextStyle(color: corMais)),
        ],
      ),
      style: TextStyle(
        fontSize: tamanho,
        fontWeight: FontWeight.w800,
        color: cor,
      ),
    );
  }
}

class IconeCalendario extends StatelessWidget {
  final double tamanho;

  const IconeCalendario({Key? key, required this.tamanho}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: tamanho,
      height: tamanho,
      child: Stack(
        children: [
          Center(
            child: Container(
              width: tamanho * 0.8,
              height: tamanho * 0.8,
              decoration: BoxDecoration(
                color: roxo,
                borderRadius: BorderRadius.circular(tamanho * 0.2),
              ),
              child: Icon(
                Icons.calendar_today,
                color: Colors.white,
                size: tamanho * 0.45,
              ),
            ),
          ),
          Positioned(
            right: 0,
            bottom: 0,
            child: Container(
              width: tamanho * 0.4,
              height: tamanho * 0.4,
              decoration: const BoxDecoration(
                color: amarelo,
                shape: BoxShape.circle,
              ),
              child: Icon(Icons.add, color: Colors.white, size: tamanho * 0.28),
            ),
          ),
        ],
      ),
    );
  }
}

class BotaoTema extends StatelessWidget {
  const BotaoTema({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final escuro = Theme.of(context).brightness == Brightness.dark;
    return IconButton(
      tooltip: escuro ? 'Modo claro' : 'Modo escuro',
      icon: Icon(escuro ? Icons.light_mode : Icons.dark_mode),
      onPressed: () {
        dados.escuro = !escuro;
        dados.avisar();
      },
    );
  }
}

Future<bool> confirmarExclusao(BuildContext context, String nome) async {
  final r = await showDialog<bool>(
    context: context,
    builder: (ctx) {
      return AlertDialog(
        title: const Text('Remover?'),
        content: Text('Deseja remover "$nome"?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancelar'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Remover'),
          ),
        ],
      );
    },
  );
  return r == true;
}

// ───────────────────────── Splash ─────────────────────────

class SplashPage extends StatefulWidget {
  final bool automatico;

  const SplashPage({Key? key, required this.automatico}) : super(key: key);

  @override
  State<SplashPage> createState() => _SplashPageState();
}

class _SplashPageState extends State<SplashPage> {
  @override
  void initState() {
    super.initState();
    if (widget.automatico) {
      Future.delayed(const Duration(milliseconds: 2500), () {
        if (mounted) {
          _irParaMenu();
        }
      });
    }
  }

  void _irParaMenu() {
    Navigator.of(context).pushReplacement(
      MaterialPageRoute(builder: (_) => const MenuPage()),
    );
  }

  @override
  Widget build(BuildContext context) {
    final p = pal(context);
    return Scaffold(
      body: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: _irParaMenu,
        child: SizedBox.expand(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const IconeCalendario(tamanho: 170),
              const SizedBox(height: 32),
              Marca(tamanho: 52, cor: p.texto, corMais: p.acento),
              const SizedBox(height: 16),
              Text(
                'Suas tarefas e contas\nsempre em dia!',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w500,
                  color: p.texto,
                ),
              ),
              const SizedBox(height: 16),
              Container(
                width: 110,
                height: 4,
                decoration: BoxDecoration(
                  color: p.acento,
                  borderRadius: BorderRadius.circular(4),
                ),
              ),
              const SizedBox(height: 32),
              Text('Toque para continuar', style: TextStyle(color: p.suave)),
            ],
          ),
        ),
      ),
    );
  }
}

// ───────────────────────── Menu ─────────────────────────

class MenuPage extends StatelessWidget {
  const MenuPage({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final p = pal(context);
    return Scaffold(
      appBar: AppBar(
        title: const Marca(
          tamanho: 26,
          cor: Colors.white,
          corMais: Color(0xFFD9CCFF),
        ),
        actions: const [BotaoTema()],
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            children: [
              const SizedBox(height: 8),
              const IconeCalendario(tamanho: 110),
              const SizedBox(height: 20),
              Text(
                'O que você quer ver?',
                style: TextStyle(
                  fontSize: 26,
                  fontWeight: FontWeight.w800,
                  color: p.texto,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                'Escolha uma opção para continuar',
                style: TextStyle(color: p.suave, fontSize: 16),
              ),
              const SizedBox(height: 24),
              OpcaoCard(
                icone: Icons.checklist,
                titulo: 'Tarefas',
                subtitulo: 'Gerencie suas tarefas diárias',
                destaque: true,
                onTap: () {
                  Navigator.of(context).push(
                    MaterialPageRoute(builder: (_) => const TarefasPage()),
                  );
                },
              ),
              const SizedBox(height: 16),
              OpcaoCard(
                icone: Icons.account_balance_wallet,
                titulo: 'Contas',
                subtitulo: 'Acompanhe seus pagamentos',
                destaque: false,
                onTap: () {
                  Navigator.of(context).push(
                    MaterialPageRoute(builder: (_) => const ContasPage()),
                  );
                },
              ),
              const SizedBox(height: 24),
              OutlinedButton.icon(
                icon: const Icon(Icons.arrow_back),
                label: const Text('Voltar'),
                onPressed: () {
                  Navigator.of(context).pushReplacement(
                    MaterialPageRoute(
                      builder: (_) => const SplashPage(automatico: false),
                    ),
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

class OpcaoCard extends StatelessWidget {
  final IconData icone;
  final String titulo;
  final String subtitulo;
  final bool destaque;
  final VoidCallback onTap;

  const OpcaoCard({
    Key? key,
    required this.icone,
    required this.titulo,
    required this.subtitulo,
    required this.destaque,
    required this.onTap,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final p = pal(context);
    return Material(
      color: destaque ? p.claro : p.cartao,
      borderRadius: BorderRadius.circular(28),
      child: InkWell(
        borderRadius: BorderRadius.circular(28),
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(28),
            border: Border.all(color: p.borda, width: 1.5),
          ),
          child: Row(
            children: [
              Container(
                width: 72,
                height: 72,
                decoration: BoxDecoration(
                  color: roxo,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Icon(icone, color: Colors.white, size: 38),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      titulo,
                      style: TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.w800,
                        color: p.texto,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(subtitulo, style: TextStyle(color: p.suave)),
                  ],
                ),
              ),
              const CircleAvatar(
                backgroundColor: roxo,
                child: Icon(Icons.arrow_forward, color: Colors.white),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ───────────────────────── Tarefas (por dia) ─────────────────────────

class TarefasPage extends StatefulWidget {
  const TarefasPage({Key? key}) : super(key: key);

  @override
  State<TarefasPage> createState() => _TarefasPageState();
}

class _TarefasPageState extends State<TarefasPage> {
  DateTime dia = hoje();

  void _mudarDia(int delta) {
    setState(() {
      dia = DateTime(dia.year, dia.month, dia.day + delta);
    });
  }

  Future<void> _escolherData() async {
    final d = await showDatePicker(
      context: context,
      initialDate: dia,
      firstDate: DateTime(2020),
      lastDate: DateTime(2100),
    );
    if (d != null) {
      setState(() {
        dia = soDia(d);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: dados,
      builder: (context, child) {
        final p = pal(context);
        final doDia = dados.tarefas.where((t) => mesmoDia(t.data, dia)).toList();
        doDia.sort((a, b) => a.minutos.compareTo(b.minutos));
        final feitas = doDia.where((t) => t.concluida).length;

        return Scaffold(
          appBar: AppBar(
            title: const Text('Tarefas'),
            actions: const [BotaoTema()],
          ),
          floatingActionButton: FloatingActionButton.extended(
            backgroundColor: roxo,
            foregroundColor: Colors.white,
            onPressed: () => dialogoTarefa(context, dia),
            icon: const Icon(Icons.add),
            label: const Text('Nova tarefa'),
          ),
          body: Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(8, 8, 8, 0),
                child: Row(
                  children: [
                    IconButton(
                      icon: const Icon(Icons.chevron_left),
                      onPressed: () => _mudarDia(-1),
                    ),
                    Expanded(
                      child: Column(
                        children: [
                          Text(
                            rotuloDia(dia),
                            style: TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.w800,
                              color: p.texto,
                            ),
                          ),
                          Text(fmtData(dia), style: TextStyle(color: p.suave)),
                        ],
                      ),
                    ),
                    IconButton(
                      icon: const Icon(Icons.chevron_right),
                      onPressed: () => _mudarDia(1),
                    ),
                    IconButton(
                      tooltip: 'Escolher data',
                      icon: const Icon(Icons.calendar_today),
                      onPressed: _escolherData,
                    ),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
                child: Row(
                  children: List.generate(7, (i) {
                    final d = DateTime(dia.year, dia.month, dia.day + i - 3);
                    final sel = mesmoDia(d, dia);
                    final tem = dados.tarefas.any((t) => mesmoDia(t.data, d));
                    final corTexto = sel ? Colors.white : p.texto;
                    return Expanded(
                      child: GestureDetector(
                        onTap: () {
                          setState(() {
                            dia = d;
                          });
                        },
                        child: Container(
                          margin: const EdgeInsets.symmetric(horizontal: 3),
                          padding: const EdgeInsets.symmetric(vertical: 8),
                          decoration: BoxDecoration(
                            color: sel ? roxo : p.claro,
                            borderRadius: BorderRadius.circular(16),
                          ),
                          child: Column(
                            children: [
                              Text(
                                semana[d.weekday - 1],
                                style: TextStyle(fontSize: 12, color: corTexto),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                '${d.day}',
                                style: TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.w800,
                                  color: corTexto,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Container(
                                width: 6,
                                height: 6,
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  color: tem
                                      ? (sel ? amarelo : p.acento)
                                      : Colors.transparent,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    );
                  }),
                ),
              ),
              Container(
                width: double.infinity,
                margin: const EdgeInsets.fromLTRB(16, 4, 16, 8),
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: p.claro,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '$feitas de ${doDia.length} concluídas',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                        color: p.texto,
                      ),
                    ),
                    const SizedBox(height: 10),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(8),
                      child: LinearProgressIndicator(
                        value: doDia.isEmpty ? 0.0 : feitas / doDia.length,
                        minHeight: 8,
                        backgroundColor: p.cartao,
                        valueColor: const AlwaysStoppedAnimation<Color>(roxo),
                      ),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: doDia.isEmpty
                    ? Center(
                        child: Text(
                          'Nenhuma tarefa neste dia.',
                          style: TextStyle(color: p.suave),
                        ),
                      )
                    : ListView.builder(
                        padding: const EdgeInsets.only(bottom: 88),
                        itemCount: doDia.length,
                        itemBuilder: (context, i) {
                          return _itemTarefa(context, doDia[i], p);
                        },
                      ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _itemTarefa(BuildContext context, Tarefa t, Pal p) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      decoration: decCartao(p),
      child: Row(
        children: [
          Checkbox(
            value: t.concluida,
            activeColor: roxo,
            onChanged: (v) {
              t.concluida = !t.concluida;
              dados.avisar();
            },
          ),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 10),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    t.titulo,
                    style: TextStyle(
                      fontSize: 16,
                      color: t.concluida ? p.suave : p.texto,
                      decoration:
                          t.concluida ? TextDecoration.lineThrough : null,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      Icon(Icons.schedule, size: 15, color: p.acento),
                      const SizedBox(width: 4),
                      Text(
                        fmtHora(t.minutos),
                        style: TextStyle(
                          color: p.acento,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          IconButton(
            tooltip: 'Remover tarefa',
            icon: const Icon(Icons.delete_outline, color: vermelho),
            onPressed: () async {
              final ok = await confirmarExclusao(context, t.titulo);
              if (ok) {
                dados.tarefas.remove(t);
                dados.avisar();
              }
            },
          ),
        ],
      ),
    );
  }
}

Future<void> dialogoTarefa(BuildContext context, DateTime diaInicial) async {
  final ctrl = TextEditingController();
  DateTime data = diaInicial;
  TimeOfDay hora = TimeOfDay.now();

  await showDialog<void>(
    context: context,
    builder: (ctx) {
      return StatefulBuilder(
        builder: (ctx, setS) {
          return AlertDialog(
            title: const Text('Nova tarefa'),
            content: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  TextField(
                    controller: ctrl,
                    autofocus: true,
                    textCapitalization: TextCapitalization.sentences,
                    decoration: const InputDecoration(labelText: 'Tarefa'),
                  ),
                  const SizedBox(height: 12),
                  OutlinedButton.icon(
                    icon: const Icon(Icons.event),
                    label: Text('Dia: ${fmtData(data)}'),
                    onPressed: () async {
                      final d = await showDatePicker(
                        context: ctx,
                        initialDate: data,
                        firstDate: DateTime(2020),
                        lastDate: DateTime(2100),
                      );
                      if (d != null) {
                        setS(() {
                          data = soDia(d);
                        });
                      }
                    },
                  ),
                  const SizedBox(height: 8),
                  OutlinedButton.icon(
                    icon: const Icon(Icons.schedule),
                    label: Text('Hora: ${fmtHora(hora.hour * 60 + hora.minute)}'),
                    onPressed: () async {
                      final h = await showTimePicker(
                        context: ctx,
                        initialTime: hora,
                        builder: (c, child) {
                          return MediaQuery(
                            data: MediaQuery.of(c)
                                .copyWith(alwaysUse24HourFormat: true),
                            child: child!,
                          );
                        },
                      );
                      if (h != null) {
                        setS(() {
                          hora = h;
                        });
                      }
                    },
                  ),
                ],
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(ctx),
                child: const Text('Cancelar'),
              ),
              ElevatedButton(
                onPressed: () {
                  final titulo = ctrl.text.trim();
                  if (titulo.isEmpty) return;
                  dados.tarefas.add(Tarefa(
                    titulo: titulo,
                    data: data,
                    minutos: hora.hour * 60 + hora.minute,
                  ));
                  dados.avisar();
                  Navigator.pop(ctx);
                },
                child: const Text('Salvar'),
              ),
            ],
          );
        },
      );
    },
  );
}

// ───────────────────────── Contas ─────────────────────────

class ContasPage extends StatelessWidget {
  const ContasPage({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: dados,
      builder: (context, child) {
        final p = pal(context);
        final lista = List<Conta>.from(dados.contas);
        lista.sort((a, b) {
          if (a.paga != b.paga) return a.paga ? 1 : -1;
          return a.vencimento.compareTo(b.vencimento);
        });

        double pendente = 0;
        double pago = 0;
        for (final c in lista) {
          if (c.paga) {
            pago += c.valor;
          } else {
            pendente += c.valor;
          }
        }

        return Scaffold(
          appBar: AppBar(
            title: const Text('Contas'),
            actions: const [BotaoTema()],
          ),
          floatingActionButton: FloatingActionButton.extended(
            backgroundColor: roxo,
            foregroundColor: Colors.white,
            onPressed: () => dialogoConta(context),
            icon: const Icon(Icons.add),
            label: const Text('Nova conta'),
          ),
          body: Column(
            children: [
              Padding(
                padding: const EdgeInsets.all(16),
                child: Row(
                  children: [
                    Expanded(
                      child: _resumo(
                        'Pendentes',
                        pendente,
                        p.fundoPendente,
                        p.textoPendente,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _resumo('Pagas', pago, p.fundoPaga, p.textoPaga),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: lista.isEmpty
                    ? Center(
                        child: Text(
                          'Nenhuma conta cadastrada.',
                          style: TextStyle(color: p.suave),
                        ),
                      )
                    : ListView.builder(
                        padding: const EdgeInsets.only(bottom: 88),
                        itemCount: lista.length,
                        itemBuilder: (context, i) {
                          return _itemConta(context, lista[i], p);
                        },
                      ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _itemConta(BuildContext context, Conta c, Pal p) {
    final Color cor = c.paga ? p.verde : (c.vencida ? vermelho : p.laranja);
    final String status = c.paga ? 'Paga' : (c.vencida ? 'Vencida' : 'Pendente');

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      padding: const EdgeInsets.fromLTRB(14, 10, 4, 10),
      decoration: decCartao(p),
      child: Row(
        children: [
          Icon(c.paga ? Icons.check_circle : Icons.schedule, color: cor),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  c.descricao,
                  style: TextStyle(
                    fontSize: 16,
                    color: c.paga ? p.suave : p.texto,
                    decoration: c.paga ? TextDecoration.lineThrough : null,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  'Vence em ${fmtData(c.vencimento)} • $status',
                  style: TextStyle(color: cor, fontSize: 13),
                ),
              ],
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                fmtMoeda(c.valor),
                style: TextStyle(fontWeight: FontWeight.bold, color: p.texto),
              ),
              SizedBox(
                height: 30,
                child: Transform.scale(
                  scale: 0.8,
                  child: Switch(
                    value: c.paga,
                    onChanged: (v) {
                      c.paga = v;
                      dados.avisar();
                    },
                  ),
                ),
              ),
            ],
          ),
          IconButton(
            tooltip: 'Remover conta',
            icon: const Icon(Icons.delete_outline, color: vermelho),
            onPressed: () async {
              final ok = await confirmarExclusao(context, c.descricao);
              if (ok) {
                dados.contas.remove(c);
                dados.avisar();
              }
            },
          ),
        ],
      ),
    );
  }

  Widget _resumo(String titulo, double valor, Color fundo, Color texto) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: fundo,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(titulo, style: TextStyle(color: texto)),
          const SizedBox(height: 4),
          Text(
            fmtMoeda(valor),
            style: TextStyle(
              color: texto,
              fontWeight: FontWeight.bold,
              fontSize: 18,
            ),
          ),
        ],
      ),
    );
  }
}

Future<void> dialogoConta(BuildContext context) async {
  final descCtrl = TextEditingController();
  final valorCtrl = TextEditingController();
  DateTime venc = hoje();

  await showDialog<void>(
    context: context,
    builder: (ctx) {
      return StatefulBuilder(
        builder: (ctx, setS) {
          return AlertDialog(
            title: const Text('Nova conta'),
            content: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  TextField(
                    controller: descCtrl,
                    autofocus: true,
                    textCapitalization: TextCapitalization.sentences,
                    decoration: const InputDecoration(labelText: 'Descrição'),
                  ),
                  TextField(
                    controller: valorCtrl,
                    keyboardType:
                        const TextInputType.numberWithOptions(decimal: true),
                    decoration: const InputDecoration(
                      labelText: 'Valor',
                      prefixText: 'R\$ ',
                    ),
                  ),
                  const SizedBox(height: 12),
                  OutlinedButton.icon(
                    icon: const Icon(Icons.event),
                    label: Text('Vencimento: ${fmtData(venc)}'),
                    onPressed: () async {
                      final d = await showDatePicker(
                        context: ctx,
                        initialDate: venc,
                        firstDate: DateTime(2020),
                        lastDate: DateTime(2100),
                      );
                      if (d != null) {
                        setS(() {
                          venc = soDia(d);
                        });
                      }
                    },
                  ),
                ],
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(ctx),
                child: const Text('Cancelar'),
              ),
              ElevatedButton(
                onPressed: () {
                  final desc = descCtrl.text.trim();
                  final valor = double.tryParse(
                    valorCtrl.text.trim().replaceAll(',', '.'),
                  );
                  if (desc.isEmpty || valor == null || valor <= 0) return;
                  dados.contas.add(Conta(
                    descricao: desc,
                    valor: valor,
                    vencimento: venc,
                  ));
                  dados.avisar();
                  Navigator.pop(ctx);
                },
                child: const Text('Salvar'),
              ),
            ],
          );
        },
      );
    },
  );
}