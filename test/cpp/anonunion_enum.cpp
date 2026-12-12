// AN ENUMERATION DECLARED IN AN ANONYMOUS UNION (1.6.129), refused in clang++'s words at its line
struct W {
    union {
        long l;
        enum E { A, B } e;
    };
};
int main() { W w; w.l = 3; return (int)w.l - 3; }
