import 'package:flutter/material.dart';

class AjustesScreen extends StatelessWidget {
  final Function(ThemeMode) onThemeChanged;

  const AjustesScreen({super.key, required this.onThemeChanged});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Ajustes")),

      body: SafeArea(
        child: SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              children: [
                Text(
                  "Apariencia",
                  style: Theme.of(
                    context,
                  ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 10),

                Card(
                  child: ListTile(
                    leading: Icon(
                      Theme.of(context).brightness == Brightness.dark
                          ? Icons.light_mode
                          : Icons.dark_mode,
                    ),
                    title: const Text("Cambiar tema"),
                    subtitle: const Text("Alternar claro / oscuro"),
                    onTap: () {
                      final brillo = Theme.of(context).brightness;

                      onThemeChanged(
                        brillo == Brightness.dark
                            ? ThemeMode.light
                            : ThemeMode.dark,
                      );
                    },
                  ),
                ),

                const SizedBox(height: 24),

                Text(
                  "Seguridad",
                  style: Theme.of(
                    context,
                  ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 10),

                Card(
                  child: Column(
                    children: const [
                      ListTile(
                        leading: Icon(Icons.email_outlined),
                        title: Text("Cambiar correo"),
                        subtitle: Text("admin@anotate.com"),
                      ),
                      Divider(height: 1),
                      ListTile(
                        leading: Icon(Icons.lock_outline),
                        title: Text("Cambiar contraseña"),
                        subtitle: Text("Última actualización: hace 30 días"),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 24),

                Text(
                  "Acerca de",
                  style: Theme.of(
                    context,
                  ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 10),

                Card(
                  child: Column(
                    children: const [
                      ListTile(
                        leading: Icon(Icons.info_outline),
                        title: Text("Aplicación"),
                        subtitle: Text("Anotate"),
                      ),
                      Divider(height: 1),
                      ListTile(
                        leading: Icon(Icons.numbers),
                        title: Text("Versión"),
                        subtitle: Text("piloto"),
                      ),
                    ],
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
