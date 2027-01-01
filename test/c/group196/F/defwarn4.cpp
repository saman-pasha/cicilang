struct U { U(int *q) : p(q) {} U(U &&) = default; U &operator=(U &&) = default; int *p; };
struct D { D(D &&) = default; D &operator=(D &&) = default; U p; };
struct E { E(const E &) = default; E &operator=(const E &) = default; U p; };
int main() { return 0; }
