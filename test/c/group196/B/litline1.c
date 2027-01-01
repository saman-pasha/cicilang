typedef unsigned char u8;
u8 v1[] = { 5.5f,
            6.5, 7e3 };
u8 v2[] = { 5.5f,
            6.5L, 7 };
int m1[] = { 1.1f, 0.7f, 0.1f, 16777217.3f, 123456.789f, 8388608.5f, 0.99999999f,
             0.7f, -3.3f, 3.14159265358979323846L,
             1e30L, -1e30, 3e9f };
void f3(int, char, char);
void ff1(void) {
  char c =
     300L; c =
     1e30; c =
     5.5L; c =
     -2.2f; f3(1,
     1e30f, 300L); }
