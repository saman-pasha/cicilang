int abs(int); double fabs(double);
int g = sizeof(abs(2.5f));
int h = sizeof(1 || 2);
int k = sizeof(fabs(3));
static int s = sizeof(1 && 5);
int m(void) { static int t = sizeof(abs(2.5f)); int v = sizeof(abs(2.5f)); return t + v; }
int a[sizeof(abs(2.5f))];
enum { E = sizeof(abs(2.5f)) };
