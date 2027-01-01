extern "C" int printf(const char *, ...);
struct W1 { };
struct V1 { int k; bool operator==(V1 p) const { return 1; } bool operator==(W1 p) { return 1; } template <class T> bool operator==(T *p) { return 1; } };
int run1() { V1 v; const V1 c{}; bool a = v == 3; bool b = 3 == v; bool d = v != 3; bool e = 3 != v; bool f = 3 == c; return 0; }
struct W2 { };
struct V2 { int k; int operator<=>(V2 p) const { return 1; } int operator<=>(W2 p) { return 1; } template <class T> int operator<=>(T *p) { return 1; } bool operator<(int *p) { return 1; } };
int run2() { V2 v; bool a = v < 3; bool b = 3 < v; bool d = v >= 3; int e = v <=> 3; int f = 3 <=> v; return 0; }
struct W3 { };
struct V3 { int k; };
bool operator==(V3 a, int *b) { return 1; }
bool operator==(W3 a, V3 b) { return 1; }
bool operator==(V3 a, V3 b) { return 1; }
template <class T> bool operator==(V3 a, T *b) { return 1; }
template <class T> bool operator==(T a, T b) { return 1; }
int run3() { V3 v; bool a = v == 3; bool b = 3 == v; bool d = v != 3; bool e = 3 != v; return 0; }
struct W4 { };
struct V4 { int k; };
bool operator==(V4 a, int *b) { return 1; }
bool operator!=(V4 a, int *b) { return 1; }
bool operator==(W4 a, V4 b) { return 1; }
bool operator!=(V4 a, W4 b) { return 1; }
int run4() { V4 v; bool a = v == 3; bool b = 3 == v; bool d = v != 3; bool e = 3 != v; return 0; }
struct W5 { };
struct V5 { int k; };
int operator<=>(V5 a, int *b) { return 1; }
int operator<=>(W5 a, V5 b) { return 1; }
bool operator<(V5 a, W5 *b) { return 1; }
int run5() { V5 v; bool a = v < 3; bool b = 3 < v; bool d = v >= 3; int e = v <=> 3; int f = 3 <=> v; return 0; }
struct W6 { };
struct V6 { int k; bool operator==(V6 p) const { return 1; } bool operator!=(V6 p) const { return 1; } bool operator==(W6 p) const { return 1; } };
struct U6 { int k; bool operator==(W6 *p) const { return 1; } };
int run6() { V6 v; U6 u; bool a = v == 3; bool b = 3 == v; bool d = v != 3; bool e = v == u; bool f = u == v; bool g = u != v; return 0; }
int main() { return 0; }
