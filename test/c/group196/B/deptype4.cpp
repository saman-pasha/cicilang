// a deprecated class's friend and its typedefs (1.6.196)
struct [[deprecated]] Old { int v; enum Col { red }; };
struct User { friend class Old; int a; };
typedef Old O1; typedef Old *OP; using O2 = O1; using O3 = const Old;
typedef int TD [[deprecated]]; typedef TD TD2;
O1 x1; OP x2; O2 x3; TD2 x4; const O3 x5 = {1};
int main() { return x1.v + Old::red; }
