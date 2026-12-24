namespace n { struct V { int k; }; template <class T> V operator+(V a, const T &t) { return V{a.k + int(t)}; } }
struct Pl { int k; }; union Un { int k; }; template <class T> int take(Un u, T t) { return u.k + int(t); } int take(int, Pl p) { return p.k; }
int main() { Pl p{4}; Un u{1};
 p + 3;
 3 + p;
 return take(5, p) + take(u, 3L) + (n::V{1} + 4).k; }
