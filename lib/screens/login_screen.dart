
import 'package:flutter/material.dart';
import 'register_screen.dart';


class LoginScreen extends StatelessWidget {
  const LoginScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF3F5F7),

      body: SafeArea(
        child: SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.all(24),

            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [

                // LOGO Y NOMBRE DE LA APLICACION
                
Row(
  children: [
    const Icon(
      Icons.local_gas_station,
      size: 35,
      color: Color(0xFF173C55),
    ),

    const SizedBox(width: 10),

    const Text(
      'GASOPAY',
      style: TextStyle(
        fontSize: 24,
        fontWeight: FontWeight.bold,
        color: Color(0xFF173C55),
      ),
    ),

    const Spacer(),

    // Bandera de México
    ClipRRect(
      borderRadius: BorderRadius.circular(3),
      child: SizedBox(
        width: 39,
        height: 25,
        child: Row(
          children: [
            Expanded(
              child: Container(
                color: const Color(0xFF006847),
              ),
            ),

            Expanded(
              child: Container(
                color: Colors.white,
              ),
            ),

            Expanded(
              child: Container(
                color: const Color(0xFFCE1126),
              ),
            ),
          ],
        ),
      ),
    ),
  ],
),


                const SizedBox(height: 60),

                // TITULO
                const Text(
                  'Bienvenido',
                  style: TextStyle(
                    fontSize: 30,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF172D3D),
                  ),
                ),

                const SizedBox(height: 8),

                const Text(
                  'Ingresa a tu cuenta para continuar.',
                  style: TextStyle(
                    fontSize: 15,
                    color: Color(0xFF637381),
                  ),
                ),

                const SizedBox(height: 35),

                // CAMPO DE CORREO
                const Text(
                  'Correo electrónico',
                  style: TextStyle(
                    fontWeight: FontWeight.w600,
                    color: Color(0xFF263C4B),
                  ),
                ),

                const SizedBox(height: 10),

                const TextField(
                  decoration: InputDecoration(
                    hintText: 'nombre@correo.com',
                    prefixIcon: Icon(Icons.email_outlined),
                    border: OutlineInputBorder(),
                  ),
                ),

                const SizedBox(height: 22),

                // CAMPO DE CONTRASEÑA
                const Text(
                  'Contraseña',
                  style: TextStyle(
                    fontWeight: FontWeight.w600,
                    color: Color(0xFF263C4B),
                  ),
                ),

                const SizedBox(height: 10),

                const TextField(
                  obscureText: true,
                  decoration: InputDecoration(
                    hintText: 'Ingresa tu contraseña',
                    prefixIcon: Icon(Icons.lock_outline),
                    border: OutlineInputBorder(),
                  ),
                ),

                const SizedBox(height: 12),

                // OLVIDE MI CONTRASEÑA
                Align(
                  alignment: Alignment.centerRight,
                  child: TextButton(
                    onPressed: () {},
                    child: const Text(
                      '¿Olvidaste tu contraseña?',
                    ),
                  ),
                ),

                const SizedBox(height: 20),

                // BOTON DE INICIAR SESION
                SizedBox(
                  width: double.infinity,
                  height: 52,
                  child: ElevatedButton(
                    onPressed: () {},

                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF173C55),
                      foregroundColor: Colors.white,
                    ),

                    child: const Text(
                      'INICIAR SESIÓN',
                    ),
                  ),
                ),

                const SizedBox(height: 25),

                // REGISTRO

Row(
  mainAxisAlignment: MainAxisAlignment.center,
  children: [
    const Text('¿No tienes una cuenta?'),

    TextButton(
      onPressed: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => const RegisterScreen(),
          ),
        );
      },
      child: const Text('Regístrate'),
    ),
  ],
),

const SizedBox(height: 40),

                

                // PIE DE PANTALLA
                const Center(
                  child: Text(
                    'GASOPAY · Plataforma digital',
                    style: TextStyle(
                      fontSize: 12,
                      color: Color(0xFF84929D),
                    ),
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
