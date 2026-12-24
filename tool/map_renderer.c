#include <math.h>
#include <string.h>
// soft shadow: sun from the back left
void shadow(const float*h,float*o,int W,int M,float dx,float dy,float dz,int n){
 for(int y=0;y<M;y++)for(int x=0;x<W;x++){float z=h[y*W+x],s=1;for(int i=2;i<n;i+=1+i/24){int X=x+dx*i,Y=y+dy*i;if(X<0||Y<0||X>=W||Y>=M)break;float d=h[Y*W+X]-(z+dz*i);if(d>0){float q=1-d/(1.5f+i*.05f);if(q<s)s=q;if(s<=0){s=0;break;}}}o[y*W+x]=s;}}
// oblique projection: front to back, per column
void render(const float*h,const float*c,const int*id,int W,int M,float ky,float kh,int off,float*out,int*oid,int H){
 for(int x=0;x<W;x++){int top=H;for(int y=M-1;y>=0;y--){int s=(int)(y*ky-h[y*W+x]*kh)+off;if(s<0)s=0;if(s<top){int span=top-s;for(int t=s;t<top;t++){float k=span>4?1.f-.22f*(t-s)/span:1;for(int j=0;j<3;j++)out[(t*W+x)*3+j]=c[(y*W+x)*3+j]*k;oid[t*W+x]=id[y*W+x];}top=s;}}}}
