struct S { void S(); };
struct T { int T(int); };
struct U { void ~U(); };
struct V { int V; };
struct W { typedef int W; };
struct X { struct X { }; };
struct Y { enum Y { a }; };
struct Z { enum E { Z }; };
struct P { using P = int; };
struct Q { static int Q; };
struct R { void f(); int R; R(); };
int main() { }
