/* a statement past a break that holds a label of the switch is reached: its held words are said */
int g(int x) { signed char c = 0; unsigned char u = 1; switch (x) { case 1: x = 2; break;
  { case 2: c = 300; }
  { u = 700; case 3: u = 600; } } return c + u; }
int h(int x) { signed char c = 0; switch (x) { case 1: return 1; c = 301; { default: c = 302; } } return c; }
int main(void) { return g(1) + h(1); }
int k(int x) { signed char c = 0; switch (x) { case 1: { x = 1; break;
  c = 303;
  { case 2: c = 304; } } break;
  c = 305;
  case 5: { return 5;
  c = 306; } } return c; }
int m(int x) { signed char c = 0; switch (x) { default: c = 1; { case 7: return 5;
  c = 307;
  case 8: c = 308; } } return c; }
