// A TYPE DECLARED IN AN ANONYMOUS UNION (1.6.129; [class.union.anon]/1: an anonymous union's member-specification declares
// non-static data members only), refused in clang++'s words at the type's line: it built
struct W {
    int tag;
    union {
        long l;
        struct S { int a, b; } s;
    };
};
int main() { W w; w.l = 3; return (int)w.l - 3; }
