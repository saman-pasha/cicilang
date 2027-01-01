/* A REFERENCE'S INITIALIZER (1.6.132): a literal for the reference of a class that a constructor makes of it, refused in
   clang++'s words */
struct S { int v; S(int v) : v(v) {} };
int main() {
    S &r = 5;
    return r.v;
}
