import 'package:flutter/material.dart';
import 'package:anotate/screens/login_screen.dart';

class UsuarioScreen extends StatelessWidget {
  final Function(ThemeMode) onThemeChanged;

  const UsuarioScreen({super.key, required this.onThemeChanged});

  @override
  Widget build(BuildContext context) {
    final String nombre = "Juan";
    final String apellido = "Perez";
    final String correo = "anotate@gmail.com";
    final String telefono = "7575-2525";

    return Scaffold(
      appBar: AppBar(title: const Text("Perfil")),

      body: SafeArea(
        child: SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              children: [
                const SizedBox(height: 20),
                const CircleAvatar(
                  radius: 50,
                  child: Icon(Icons.person, size: 50),
                ),
                const SizedBox(height: 20),
                Text(
                  "$nombre $apellido",
                  style: const TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 6),
                Text(correo, style: TextStyle(color: Colors.grey[600])),
                const SizedBox(height: 10),
                Text(
                  "Tel: $telefono",
                  style: TextStyle(color: Colors.grey[600]),
                ),
                const SizedBox(height: 40),
                Card(
                  child: Column(
                    children: [
                      ListTile(
                        leading: const Icon(Icons.person_outline),
                        title: const Text("Nombre"),
                        subtitle: Text(nombre),
                      ),
                      const Divider(height: 1),
                      ListTile(
                        leading: const Icon(Icons.badge_outlined),
                        title: const Text("Apellido"),
                        subtitle: Text(apellido),
                      ),
                      const Divider(height: 1),
                      ListTile(
                        leading: const Icon(Icons.email_outlined),
                        title: const Text("Correo"),
                        subtitle: Text(correo),
                      ),
                      const Divider(height: 1),
                      ListTile(
                        leading: const Icon(Icons.phone_outlined),
                        title: const Text("Teléfono"),
                        subtitle: Text(telefono),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 24),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    onPressed: () {
                      Navigator.pushAndRemoveUntil(
                        context,
                        MaterialPageRoute(
                          builder: (context) =>
                              LoginScreen(onThemeChanged: onThemeChanged),
                        ),
                        (route) => false,
                      );
                    },
                    icon: const Icon(Icons.logout),
                    label: const Text("Cerrar sesión"),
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
