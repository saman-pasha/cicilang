__attribute__((warn_unused_result)) int f(void);
int g(void);
int m(int c) {
  if (c) ;
  while (c) ;
  for (f(); c; f());
  for (g(); c; f());
  g();
  for (int i = 0; i < 3; f()) g();
  while (c);
  { f(); }
  for (c; c; c) { f(); }
  return 0;
}
int n(int c) { for (f(); c; f()); return 0; }
int o(int c) {
  if (c) { while (c); g(); f(); }
  while (c) { for (; c; f());
    f(); char d = 300; }
  char e = 300;
  if (c); else if (c) f();
  while (c);
  { f(); }
  char k = 400;
  if (c);
  char l = 400;
  return 0;
}
