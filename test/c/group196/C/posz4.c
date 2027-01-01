#define PO(n) __attribute__((pass_object_size(n)))
int a3(int x PO(0));
int main(void) { return 0; }
