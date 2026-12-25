int a = alignof(void);
int b = sizeof(void);
int f() {
  return sizeof(void)
    + alignof(void)
    + sizeof(int());
}
int c = sizeof(const void *) + sizeof(int (*)());
