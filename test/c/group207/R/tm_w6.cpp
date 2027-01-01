extern "C" int printf(const char *, ...);
template <class T1> concept I1 = sizeof(T1) == 4;
template <class T1> struct Z1 { constexpr operator double() const requires I1<T1> { return 1; } };
int go1(){ Z1<char> z1; double d1 = z1;
  return z1 + 1; }
int main() { return 0; }
