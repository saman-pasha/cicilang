typedef struct node { struct node *next; int v; } node;
typedef node *np; typedef int *ip;
static void t1(np n) { n = 5; }
static void t2(ip n) { n = 5; }
static void t3(void) { ip k = 0; k = 5; np z = 0; z = 5; }
void t4(np n) { n = 5; }
