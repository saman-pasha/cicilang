template <class T> constexpr bool b = sizeof(T) == 1; template <class T> constexpr int k = 3; struct S { static constexpr bool z = true; }; constexpr bool gb = true;
bool f1() { return b<char>; }
int main(int c, char **) {
  if (c == 1) return b<int>;
  if (c == 2) return S::z;
  if (c == 3) return gb;
  if (c == 4) return k<int>;
  if (c == 5) return (false);
  return true;
}
