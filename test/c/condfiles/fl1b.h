#define M(x) x
typedef enum
{ FOO_CALL(M(1), ,X, ),
  END
} vmi;
