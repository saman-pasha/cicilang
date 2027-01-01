/* a name that only _Generic's choice holds is used (1.6.214), and an object that only sizeof names is not needed */
static char only_size[3]; static const int cst = 4; static int set_only; static int in_generic(void);
int main(int argc, char **argv) {
  int i = 7; const int *c = &i; int *p = &i; char un; typedef int utd;
  set_only = 1;
  return _Generic(argc > 5 ? c : p, const int *: 0, int *: 1) + _Generic(argv, char **: 0, default: 1) + _Generic(in_generic(), int: 0) + (sizeof(only_size) == 3 ? 0 : 1); }
