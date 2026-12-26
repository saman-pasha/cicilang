struct S { static const int &cm; static int &&rr; static int &r2; static const int &d; struct T { static int &q; }; }; int g;
const int &S::cm; int &&S::rr; int &S::r2 = g; const int &S::d = 3; int &S::T::q;
template <class T> struct U { static T &u; }; template <class T> T &U<T>::u;
namespace n { struct W { static int &y; }; } int &n::W::y;
int main() { int &k; return 0; }
