struct B { int b = 1; virtual ~B() {} }; struct D : B { int d = 2; }; D gd; B &gb = gd;
D &d = static_cast<D &>(gb); const long &cl = static_cast<long>(3); const D &dd = static_cast<const D &>(gb); int gi = 5; const double &cdb = (double)gi; D &&rr = static_cast<D &&>(gd); B &up = static_cast<B &>(gd);
namespace u { struct T { int v; }; T f(int a) { return T{a}; } } using u::f; const u::T &tf = u::f(3); int main() { const u::T &f = u::f(4); return d.d + dd.b + (int)cl + (int)cdb + rr.d + up.b + tf.v + f.v - 21; }
