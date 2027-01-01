// C++'s range-based for in C, a function of a record's result in a block (1.6.214)
int arr[3]; void g_1(int n_1) { for (int x_1 : arr) n_1 = 1;
 n_1 = zz; }
int arr[3]; void g_2(int n_2) { for (char *x_2 : arr) { n_2 = 1; }
 n_2 = zz; }
int arr[3]; void g_3(int n_3) { for (int x_3 : arr) { n_3 = x_3; }
 n_3 = 3; }
int arr[3]; void g_4(int n_4) {
 int x_4;
 for (x_4 : arr) n_4 = 1;
 n_4 = zz; }
int arr[3]; void g_5(int n_5) {
 for (int x_5 : arr)
  n_5 = x_5;
 n_5 = zz; }
int arr[3]; void g_6(int n_6) {
 for (int x_6 : arr)
  { n_6 = x_6; n_6 = y_6; }
 n_6 = zz; }
