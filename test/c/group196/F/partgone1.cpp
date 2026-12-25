struct Z { const int q; };
struct K { Z z; K(int) {} };
struct K2 { Z z; int k; K2(int) : k(1) {} };
struct K3 { Z z[2]; K3(int); };
K3::K3(int) {}
struct Zr { int &q; }; struct K4 { Zr z; K4() {} };
struct K5 { Z z; K5() : z() {} };
struct K6 { Z z{1}; Z y; K6(int) : y{2} {} };
struct K7 : Z { K7(int) {} };
