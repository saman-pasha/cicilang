// a named result beside another, a class with a destructor and no copy constructor (1.6.214)
#include <cstdio>
struct T { int k; T(int x) : k(x) {} ~T() { std::printf("gone %d\n", k); } };
static void f(int k) { if (k > 2) throw k; }
static T make(int k) { T b(k); f(k); return b; }
static T two(int k) { T b(k); if (k == 5) { T c(9); f(k); return c; } f(k); return b; }
int main() { try { T c = make(4); } catch (int e) { std::printf("caught %d\n", e); } T d = make(1); try { two(5); } catch (int e) { std::printf("caught %d\n", e); } try { two(3); } catch (int e) { std::printf("caught %d\n", e); } return 0; }
