constexpr int f(int a) { return a + 1; }
struct O { struct In { int v[f(1)]; }; In i[2]; static constexpr int w = f(0); In j[w]; };
int main() { O o; o.i[1].v[1] = 3; return sizeof(O) + o.i[1].v[1]; }
