package com.ejemplo.jfrog;

/**
 * Aplicación de ejemplo simple para demostración de JFrog
 */
public class App {
    
    /**
     * Saluda al usuario
     * @param name Nombre del usuario
     * @return Saludo personalizado
     */
    public static String greet(String name) {
        if (name == null || name.isEmpty()) {
            throw new IllegalArgumentException("El nombre no puede estar vacío");
        }
        return "¡Hola, " + name + "! Bienvenido a JFrog.";
    }
    
    /**
     * Calcula el factorial de un número
     * @param n Número para calcular factorial
     * @return Factorial de n
     * @throws IllegalArgumentException si n < 0
     */
    public static long factorial(int n) {
        if (n < 0) {
            throw new IllegalArgumentException("El número no puede ser negativo");
        }
        if (n == 0 || n == 1) {
            return 1;
        }
        long result = 1;
        for (int i = 2; i <= n; i++) {
            result *= i;
        }
        return result;
    }
    
    /**
     * Verifica si un número es primo
     * @param n Número a verificar
     * @return true si es primo, false si no
     */
    public static boolean isPrime(int n) {
        if (n < 2) {
            return false;
        }
        for (int i = 2; i <= Math.sqrt(n); i++) {
            if (n % i == 0) {
                return false;
            }
        }
        return true;
    }
    
    /**
     * Método principal
     */
    public static void main(String[] args) {
        System.out.println("╔════════════════════════════════════════════════════════╗");
        System.out.println("║   Ejemplo de Aplicación Maven para JFrog Artifactory   ║");
        System.out.println("╚════════════════════════════════════════════════════════╝");
        System.out.println();
        
        // Ejemplos de uso
        System.out.println("Ejemplo 1: Saludar");
        System.out.println("  " + greet("Antonio"));
        System.out.println();
        
        System.out.println("Ejemplo 2: Factorial");
        System.out.println("  factorial(5) = " + factorial(5));
        System.out.println();
        
        System.out.println("Ejemplo 3: Números primos");
        System.out.println("  isPrime(17) = " + isPrime(17));
        System.out.println("  isPrime(18) = " + isPrime(18));
        System.out.println();
        
        System.out.println("✅ Aplicación ejecutada exitosamente");
        System.out.println("Esta aplicación está empaquetada y desplegada en JFrog Artifactory");
    }
}
