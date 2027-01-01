struct N { N(N &&); N(); N &operator=(N &&); };
struct W { N n; W() = default; W(const W &) = default; W(W &&) = default; W &operator=(const W &) = default; };
struct V { N n; V(); V(const V &) = default; };
int main() { W a;
 W b = a;
 V c;
 V d(c);
 b = a; }
