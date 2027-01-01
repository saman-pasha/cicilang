/* size_t with no header (1.6.218): clang corrects it to sizeof, a declaration's names are undeclared, and a for's first part ends at the word */
int g1(int *s) {
  size_t rounds = *s, more;
  return s[0];
}
void g2(int *s) {
  size_t a[3];
  for (size_t i = 0; i < 3; ++i) s[0] = 1;
}
void g3(int *s) {
  for (size_t *p = 0; p; ++p) s[0] = 1;
}
