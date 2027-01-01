// an implicitly deleted default constructor of an instance (1.6.214)
struct Nd { Nd(int); }; struct Dd { ~Dd() = delete; };
template<class T> struct B6 { T &r; };
template<class T> struct B7 { const T c; };
template<class T> struct B8 { T c; };
template<class T> struct B9 : T { };
B6<int> b7;
int f() { B7<int> a; B8<Nd> b; B9<Nd> c; B8<Dd> d; return 0; }
B8<Nd> *p = new B8<Nd>;
struct Q : B8<Nd> { }; Q q;
