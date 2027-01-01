union U { int a; float b; };
struct S { int a; };
struct E { };
class K { public: int k; };
U w = 3;
S s = 4;
E e = 5;
K k = 2.5;
namespace n { S s2 = 7; }
struct H { static S hs; };
S H::hs = 8;
int v = s;
