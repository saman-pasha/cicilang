struct Bx { int *p = nullptr; };
struct Node { int v; Bx byid; };
Node z[2];
Node &at(int i) { return z[i]; }
int main() { z[1] = Node{6, {}}; at(1) = Node{6, {}}; }
