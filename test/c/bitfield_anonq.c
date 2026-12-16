struct S {
  const struct { int b; } v : 3;
  union {
    int q;
  } w : 2;
};
