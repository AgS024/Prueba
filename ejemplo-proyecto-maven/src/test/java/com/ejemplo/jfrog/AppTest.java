package com.ejemplo.jfrog;

import org.junit.Test;
import static org.junit.Assert.*;

/**
 * Tests unitarios para la clase App
 * Estos tests se ejecutan automáticamente durante el build Maven
 */
public class AppTest {
    
    // ============================================
    // Tests para método greet()
    // ============================================
    
    @Test
    public void testGreetWithValidName() {
        String result = App.greet("Antonio");
        assertEquals("¡Hola, Antonio! Bienvenido a JFrog.", result);
    }
    
    @Test
    public void testGreetWithDifferentName() {
        String result = App.greet("María");
        assertTrue(result.contains("María"));
        assertTrue(result.contains("Bienvenido a JFrog"));
    }
    
    @Test(expected = IllegalArgumentException.class)
    public void testGreetWithNullName() {
        App.greet(null);
    }
    
    @Test(expected = IllegalArgumentException.class)
    public void testGreetWithEmptyName() {
        App.greet("");
    }
    
    // ============================================
    // Tests para método factorial()
    // ============================================
    
    @Test
    public void testFactorialOfZero() {
        assertEquals(1, App.factorial(0));
    }
    
    @Test
    public void testFactorialOfOne() {
        assertEquals(1, App.factorial(1));
    }
    
    @Test
    public void testFactorialOfFive() {
        assertEquals(120, App.factorial(5));
    }
    
    @Test
    public void testFactorialOfTen() {
        assertEquals(3628800, App.factorial(10));
    }
    
    @Test(expected = IllegalArgumentException.class)
    public void testFactorialOfNegativeNumber() {
        App.factorial(-1);
    }
    
    // ============================================
    // Tests para método isPrime()
    // ============================================
    
    @Test
    public void testIsPrimeForPrimeNumbers() {
        assertTrue(App.isPrime(2));
        assertTrue(App.isPrime(3));
        assertTrue(App.isPrime(5));
        assertTrue(App.isPrime(7));
        assertTrue(App.isPrime(11));
        assertTrue(App.isPrime(13));
        assertTrue(App.isPrime(17));
    }
    
    @Test
    public void testIsPrimeForNonPrimeNumbers() {
        assertFalse(App.isPrime(1));
        assertFalse(App.isPrime(4));
        assertFalse(App.isPrime(6));
        assertFalse(App.isPrime(8));
        assertFalse(App.isPrime(9));
        assertFalse(App.isPrime(10));
        assertFalse(App.isPrime(12));
        assertFalse(App.isPrime(15));
    }
    
    @Test
    public void testIsPrimeForZeroAndNegative() {
        assertFalse(App.isPrime(0));
        assertFalse(App.isPrime(-1));
        assertFalse(App.isPrime(-5));
    }
    
    @Test
    public void testIsPrimeForLargeNumbers() {
        assertTrue(App.isPrime(97));
        assertTrue(App.isPrime(101));
        assertFalse(App.isPrime(100));
        assertFalse(App.isPrime(102));
    }
}
