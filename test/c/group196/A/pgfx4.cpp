#pragma redefine_extname f g
int f() { return 1; }
extern "C" int g() { return 2; }
extern "C" { static int h() { return 3; } }
#pragma redefine_extname k g
extern "C" int k();
#pragma redefine_extname q g
namespace n { int q() { return 4; } struct s { int q() { return 5; } }; }
#pragma options align=packed
struct p { char a; int b; };
#pragma options align=reset
int main() { return f() + k() + h() + n::q() + n::s().q() + sizeof(p); }
