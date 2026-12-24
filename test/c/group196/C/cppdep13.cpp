template <class T> struct [[deprecated("tm")]] TT { T t; TT<T> *n; };
template <class U> U tf(U u) { return u; }
template <class U> struct W { TT<int> a; };
struct [[deprecated]] Old { int v; };
template <class U> Old tg(U) { return Old{1}; }
template <class T = Old> struct Dflt { T t; };
int f() { return tf(1) + tg(2).v; }
W<int> w; Dflt<> d; TT<const char *> tp; TT<unsigned int> tu;
using Alias = Old; Alias al; typedef Old *OP; OP op;
struct Z { Old o; operator Old() const { return o; } friend Old; Old operator+(Old x) { return x; } };
void g(Z z) { Old q = z; Old r = z + q; (void)r; auto l = [](auto p) { Old k = p; return k.v; }; l(q); }
int Old::*pm = &Old::v; int s = sizeof(Old), t2 = sizeof(Old *);
void thr() { try { throw Old{2}; } catch (const Old &e) { (void)e; } catch (...) {} }
template <> struct W<Old> { int q; }; W<Old> wo;
int arr[sizeof(Old)]; Old *na = nullptr; const Old co = {4}; static Old so; extern Old eo; Old fa(), *fb();
