// the twin of funcobjects.c over std::: the function objects over strings, complex numbers, bitsets and optionals (1.6.145)
#include <cstdio>
#include <functional>
#include <string>
#include <complex>
#include <bitset>
#include <optional>
using namespace std;
int main() {
    string p = "pear-of-a-long-name-past-sixteen", q = "apple-of-a-long-name-past-sixteen";
    printf("strings: %d %d %d %d %d %d\n", (int)less<string>()(p, q), (int)greater<string>()(p, q), (int)less_equal<string>()(q, q), (int)greater_equal<string>()(q, p), (int)equal_to<string>()(p, p), (int)not_equal_to<string>()(p, q));
    string pq = plus<string>()(p, q);
    printf("plus: %zu %.6s\n", pq.size(), pq.c_str() + 32);
    complex<double> a = {1.5, 2.0}, b = {0.5, -1.0};
    complex<double> s = plus<complex<double>>()(a, b), d = minus<complex<double>>()(a, b), m = multiplies<complex<double>>()(a, b), v = divides<complex<double>>()(a, b), n = negate<complex<double>>()(a);
    printf("complex: %g %g, %g %g, %g %g, %g %g, %g %g, %d %d\n", s.real(), s.imag(), d.real(), d.imag(), m.real(), m.imag(), v.real(), v.imag(), n.real(), n.imag(), (int)equal_to<complex<double>>()(a, a), (int)not_equal_to<complex<double>>()(a, b));
    bitset<8> x = 12, y = 10;
    bitset<8> ba = bit_and<bitset<8>>()(x, y), bo = bit_or<bitset<8>>()(x, y), bx = bit_xor<bitset<8>>()(x, y), bn = bit_not<bitset<8>>()(x);
    printf("bitset: %lu %lu %lu %lu\n", ba.to_ulong(), bo.to_ulong(), bx.to_ulong(), bn.to_ulong());
    optional<int> o = 3, e = nullopt;
    printf("optional: %d %d %d %d\n", (int)logical_and<optional<int>>()(o, e), (int)logical_or<optional<int>>()(o, e), (int)logical_not<optional<int>>()(e), (int)logical_not<optional<int>>()(o));
    return 0;
}
