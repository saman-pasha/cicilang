int a[3];
const int c[3] = {4, 5, 6};
int (&r)[2] = const_cast<int (&)[2]>(a);
int (&s)[3] = const_cast<int (&)[3]>(c);
long (&t)[3] = const_cast<long (&)[3]>(a);
int main() { return 0; }
