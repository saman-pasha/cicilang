struct F { int a, b; }; F fs[3]; int n; bool push(const F &t) { fs[n++] = t; return n < 3; }
int main() { try { while (true) if (!push({n, 1})) throw F{n, 2}; } catch (const F &f) { return f.a * 10 + f.b; } }
