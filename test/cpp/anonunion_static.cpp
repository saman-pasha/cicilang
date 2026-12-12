// AN ANONYMOUS UNION AT NAMESPACE SCOPE IS `static' (1.6.131; [class.union.anon]/2): one that is not is refused in
// clang++'s words
union { int a; float b; };
int main() { a = 1; return a; }
