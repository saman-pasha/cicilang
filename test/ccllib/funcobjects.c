/* the function objects of <functional.pl> over instances (1.6.145): less and the other comparisons over two strings,
   plus over two strings, the arithmetic over two complex numbers, the bit operators over two bitsets and the logical
   ones over two optionals each take the type macro's function, as the operator written in the program does. Until
   1.6.145 each was C's own operator, and `less(p, q)' over two strings was C's `invalid operands'. The twin calls
   std::less<std::string> and the rest */
#include <stdio.h>
#include <functional.pl>
#include <string.pl>
#include <complex.pl>
#include <bitset.pl>
#include <optional.pl>
int main(void) {
    string p = "pear-of-a-long-name-past-sixteen", q = "apple-of-a-long-name-past-sixteen";
    printf("strings: %d %d %d %d %d %d\n", less(p, q), greater(p, q), less_equal(q, q), greater_equal(q, p), equal_to(p, p), not_equal_to(p, q));
    string pq = plus(p, q);
    printf("plus: %zu %.6s\n", len(pq), c_str(pq) + 32);
    complex<double> a = {1.5, 2.0}, b = {0.5, -1.0};
    complex<double> s = plus(a, b), d = minus(a, b), m = multiplies(a, b), v = divides(a, b), n = negate(a);
    printf("complex: %g %g, %g %g, %g %g, %g %g, %g %g, %d %d\n", real(s), imag(s), real(d), imag(d), real(m), imag(m), real(v), imag(v), real(n), imag(n), equal_to(a, a), not_equal_to(a, b));
    bitset<8> x = 12, y = 10;
    bitset<8> ba = bit_and(x, y), bo = bit_or(x, y), bx = bit_xor(x, y), bn = bit_not(x);
    printf("bitset: %lu %lu %lu %lu\n", to_ulong(ba), to_ulong(bo), to_ulong(bx), to_ulong(bn));
    optional<int> o = 3, e = nullopt;
    printf("optional: %d %d %d %d\n", logical_and(o, e), logical_or(o, e), logical_not(e), logical_not(o));
    return 0;
}
