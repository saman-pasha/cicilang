// OBJECTS AND LISTS OF CLASSES WHOSE DEFAULT MEMBER INITIALIZER IS AN ERROR (1.6.219)
struct Y { Y(int); };
struct P { int a; };
struct R1 { Y y = Y(); };
struct R2 { const int k = nosuch; int &r = nosuch2; R2() {} };
struct R3 { Y y = Y(); int z; };
struct R4 : R3 { };
R1 g1; R4 g4;
R3 f() { return {}; }
int main() { R1 a; R1 b{}; R4 c; R2 d; R3 e = { }; return 0; }
