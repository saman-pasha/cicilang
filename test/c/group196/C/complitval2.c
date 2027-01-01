/* cicilang 1.6.214: what is no constant in a static object's initializer: elements, objects' values */
static const int arr[] = {1, 2};
struct P { int a, b; }; static const struct P sp = {1, 2};
int y1 = arr[1];
int y2 = sp.b;
int y3 = *arr;
int y4 = ((int[]){1, 2})[1];
int y5 = *&(int){1};
int y6 = (struct P){y1}.a;
int *y7 = (struct { int q[2]; }){{1, 2}}.q;
