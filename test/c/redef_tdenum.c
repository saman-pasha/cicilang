/* A TYPEDEF'S ENUM OF NO TAG DEFINED AGAIN (1.6.168; C17 6.7.2.2/3): its enumerators are refused at the second one's line,
   where the item could not be read */
typedef enum { A, B } t;
typedef enum { A, B } t;
int main(void) { return A; }
