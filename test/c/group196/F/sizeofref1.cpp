// sizeof and alignof of a reference type are its referent's ([expr.sizeof]/2) (1.6.214)
extern "C" int printf(const char *, ...); struct P { char c[5]; };
template <class T> int k() { return sizeof(T); } template <class T> int al() { return alignof(T); } using R = int (&)[3]; typedef char &C; using PR = P &;
int main() { printf("%d %d %d %d %d %d\n", (int) sizeof(int &), (int) sizeof(char &&), (int) sizeof(R), (int) sizeof(C), (int) sizeof(PR), (int) sizeof(int (&)[3])); printf("%d %d %d %d %d\n", k<int &>(), k<char &>(), k<R>(), k<P &>(), k<const P &&>()); printf("%d %d %d %d\n", al<char &>(), al<R>(), al<P &>(), (int) alignof(short &)); static_assert(sizeof(char (&)[7]) == 7); char b[sizeof(R)]; printf("%d\n", (int) sizeof b); }
