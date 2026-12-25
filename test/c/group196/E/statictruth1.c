typedef struct { int a; } TS; struct { int b; } obj; int arr[3]; int fn(void); static _Bool b1 = arr, b2 = fn, b3 = &obj, b4 = "s"; TS *p; _Bool b5 = &arr[1], b6 = arr + 1;
int main(void) { return b1 + b2; }
