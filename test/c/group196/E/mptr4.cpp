struct B { int x; int f(int); int g(int) noexcept; virtual int h(); double d; }; struct D : B { int y; }; struct U { int x; };
typedef int B::*PM; using PF = int (B::*)(int); struct H { PM p = &B::x; int D::*q = &D::y; PF f = nullptr; PM z = 0; PF n = &B::g; };
int main() { PM p = &B::x; int D::*q = &B::x; int D::*r = p; bool b = p; const int B::*c = p; PF f = &B::f; PF g = &B::g; int (D::*h)(int) = f; if (p && f) b = f; PM z = nullptr; z = 0; z = p; h = &B::f; q = p; bool t = !p; int B::*arr[2] = {p, &B::x}; const PM k = p; auto a = &B::d; double B::*dd = a; return b + t; }
