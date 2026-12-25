struct N { N(N &&); N(int); };
struct W { N n; W() = default; W(const W &) = default; ~W() = default; };
struct X { ~X() = delete; }; struct Y { X x; Y(); ~Y() = default; }; struct U { int &r; U &operator=(const U &) = default; U &operator=(U &&) = default; };
union V { N n; V() = default; V(const V &) = default; };
int main() { W a;
 Y y;
 int i = 0; U u{ i }, v{ i };
 u = v;
 u = static_cast<U &&>(v);
 V w; }
