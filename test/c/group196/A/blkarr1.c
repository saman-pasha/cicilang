// (1.6.218) a block's extern array has the bound of the file's
extern int arr[];
int sz(void) { extern int arr[4]; return sizeof arr; }
int arr[4];
int g(int (*p)[]);
int main(void) { extern int arr[]; int g(int (*)[3]); return sizeof arr + sz() - 32; }
int g(int (*p)[]) { return 0; }
