struct B { int b = 1; virtual ~B() {} }; struct D : B { int d = 2; }; D gd; B &gb = gd;
D &d = static_cast<D &>(gb); const D &dd = static_cast<const D &>(gb); D &d3 = (D &)gb; D *dp = static_cast<D *>(&gb); D &d4 = dynamic_cast<D &>(gb); int gi = 3; int &ri = const_cast<int &>((const int &)gi); unsigned &ru = reinterpret_cast<unsigned &>(gi);
int main() { return d.d + dd.b + d3.d + dp->d + d4.d + ri + ru - 15; }
