// A FUNCTIONAL CAST IN BRACES THAT NARROWS (1.6.219)
typedef unsigned char U8;
using I8 = signed char;
int main() {
  int a = U8{300};
  int b = I8{200};
  int c = (unsigned char){300};
  unsigned char d{300};
  U8 e{300};
  U8 f = {300};
  int i = int{2.5};
  float g = float{1e300};
  unsigned u = unsigned{-1};
  return U8{300} + U8{-1};
}
