extern "C" int printf(const char *, ...);
struct M { int id; M(int i) : id(i) { printf("M%d ", i); } M(const M &o) : id(o.id + 100) { printf("C%d ", id); } ~M() { printf("~%d ", id); } }; struct Agg { M m; int k = 4; }; struct Ag2 { M m; int k; };
int main() { Agg g{M(7)}; printf("| "); Ag2 h{M(8), 1}; printf("| "); Ag2 i{M(8)}; printf("| ");  Ag2 *p = new Ag2{M(9), 2}; delete p; }
