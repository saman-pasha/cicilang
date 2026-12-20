int f(void);
int arr[2] = {1, 2, f()};
int main(void) { return arr[0]; }
