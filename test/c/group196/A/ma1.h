#define PICK(a, b) b
static int from_header = PICK(1,
#ifdef TWICE
  60
#else
  61
#endif
);
