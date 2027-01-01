// TYPES DECLARED IN AN ANONYMOUS UNION, THE CLASS USED AFTER (1.6.219)
struct W {
    union {
        long l;
        enum E { A, B } e;
        struct Q { int z; } q;
        struct { int k; };
    };
    int f() { return l + z1; }
};
int main() { W w; w.l = 3; w.k = 2; w.nosuch = 1; return (int)w.l - 3; }
