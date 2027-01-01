extern "C" int printf(const char *, ...);
struct W1 { int a; };
bool operator<(int a, W1 *b) { return 1; }
int run1() { return 0; }
struct W2 { int a; };
bool operator<(int a, W2 *b);
bool operator<(int a, W2 *b) { return 1; }
int run2() { return 0; }
namespace n3 { struct W3 { int a; }; bool operator<(int a, W3 *b) { return 1; } }
int run3() { return 0; }
struct W4 { int a; friend bool operator<(int a, W4 *b) { return 1; } friend bool operator-(W4 *b); };
int run4() { return 0; }
struct W5 { int a; }; typedef W5 *WP5; typedef int (*FP)(W5); typedef int W5::*MP5;
bool operator<(int a, WP5 b5) { return 1; }
bool operator<(int a, FP b5) { return 1; }
bool operator<(int a, MP5 b5) { return 1; }
bool operator<(int a, W5 b5[]) { return 1; }
bool operator<(int a, const WP5 &b5) { return 1; }
template <class T> bool operator<(T *a, int b5) { return 1; }
template <class T> bool operator<(int a, int b5) { return 1; }
template <int N> bool operator<(int (&a)[N], int b5) { return 1; }
template <class T> bool operator<(int a, WP5 b5) { return 1; }
int run5() { return 0; }
struct W6 { int a; friend int operator()(W6 a); friend int operator[](W6 a, int b); friend W6 &operator=(W6 &a, int b); };
int run6() { return 0; }
template <class T> struct V7 { T a; typedef T *P7; friend bool operator<(T *a, int b) { return 1; } friend bool operator<(V7 *a, int b) { return 1; } friend bool operator>(P7 a, int b) { return 1; } friend bool operator<(V7 a, int *b) { return 1; } friend bool operator<(int a, int b) { return 1; } };
int run7() { return 0; }
struct W8 { int a; friend int operator%(W8 a); friend int operator%(W8 a, int b, int c); friend int operator!(W8 a, int b); };
int operator%(W8 a, W8 b, int c);
int run8() { return 0; }
int main() { return 0; }
