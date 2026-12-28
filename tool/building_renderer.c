#include <math.h>
typedef struct{float x,y,z;}V;
static V v(float x,float y,float z){V r={x,y,z};return r;}
static V add(V a,V b){return v(a.x+b.x,a.y+b.y,a.z+b.z);} static V sub(V a,V b){return v(a.x-b.x,a.y-b.y,a.z-b.z);} static V mul(V a,float s){return v(a.x*s,a.y*s,a.z*s);}
static float dot(V a,V b){return a.x*b.x+a.y*b.y+a.z*b.z;} static float len(V a){return sqrtf(dot(a,a));} static V nrm(V a){return mul(a,1/(len(a)+1e-9f));}
static V crs(V a,V b){return v(a.y*b.z-a.z*b.y,a.z*b.x-a.x*b.z,a.x*b.y-a.y*b.x);}
static float cl(float x,float a,float b){return x<a?a:x>b?b:x;}
static float box(V p,V c,V b,float r){V q=v(fabsf(p.x-c.x)-b.x+r,fabsf(p.y-c.y)-b.y+r,fabsf(p.z-c.z)-b.z+r);V m=v(fmaxf(q.x,0),fmaxf(q.y,0),fmaxf(q.z,0));return len(m)+fminf(fmaxf(q.x,fmaxf(q.y,q.z)),0)-r;}
static float cap(V p,V a,V b,float r){V pa=sub(p,a),ba=sub(b,a);float h=cl(dot(pa,ba)/dot(ba,ba),0,1);return len(sub(pa,mul(ba,h)))-r;}
static float cyl(V p,V c,float r,float h){float d=sqrtf((p.x-c.x)*(p.x-c.x)+(p.z-c.z)*(p.z-c.z))-r,y=fabsf(p.y-c.y)-h;return fminf(fmaxf(d,y),0)+sqrtf(powf(fmaxf(d,0),2)+powf(fmaxf(y,0),2));}
static float cone(V p,V c,float r,float h){float R=sqrtf((p.x-c.x)*(p.x-c.x)+(p.z-c.z)*(p.z-c.z)),y=p.y-c.y;float n=1/sqrtf(r*r+h*h);return fmaxf((R*h+y*r-r*h)*n,-y);}
// gable roof: ridge along x
static float roof(V p,V c,float hx,float hz,float h,float t){float y=p.y-c.y,z=fabsf(p.z-c.z);float n=1/sqrtf(hz*hz+h*h);float d=(z*h+y*hz-hz*h)*n;return fmaxf(fmaxf(d,-d-t),fmaxf(fabsf(p.x-c.x)-hx,-y-.06f));}
static float gable(V p,V c,float hx,float hz,float h){float y=p.y-c.y,z=fabsf(p.z-c.z);float n=1/sqrtf(hz*hz+h*h);return fmaxf(fmaxf((z*h+y*hz-hz*h)*n,-y),fabsf(p.x-c.x)-hx);}
static float discX(V p,V c,float r,float t){float R=sqrtf((p.y-c.y)*(p.y-c.y)+(p.x-c.x)*(p.x-c.x));return fmaxf(R-r,fabsf(p.z-c.z)-t);}
enum{GRASS,STONE,WALL,ROOF,WOOD,DOOR,GLOW,GOLD,PAGE,METAL,TARGET,CLOTH,LEAF,TIMBER};
static void hit(float d,int m,float*D,int*M){if(d<*D){*D=d;*M=m;}}
static float torus(V p,V c,float R,float r){float d=sqrtf((p.x-c.x)*(p.x-c.x)+(p.y-c.y)*(p.y-c.y))-R;return sqrtf(d*d+(p.z-c.z)*(p.z-c.z))-r;}
static float lantern(V p,int*M){float D=1e9;int m=0;
 hit(cyl(p,v(0,.02f,0),.56f,.05f)-.03f,GOLD,&D,&m);hit(cyl(p,v(0,.16f,0),.46f,.07f)-.03f,WOOD,&D,&m);
 hit(cyl(p,v(0,.68f,0),.33f,.42f)-.03f,GLOW,&D,&m);
 for(int i=0;i<6;i++){float a=i*1.0472f+.3f;hit(cap(p,v(.42f*cosf(a),.22f,.42f*sinf(a)),v(.42f*cosf(a),1.14f,.42f*sinf(a)),.036f),GOLD,&D,&m);}
 hit(cyl(p,v(0,.68f,0),.44f,.022f)-.012f,GOLD,&D,&m);hit(cyl(p,v(0,1.17f,0),.48f,.05f)-.03f,GOLD,&D,&m);
 hit(cone(p,v(0,1.22f,0),.56f,.42f)-.02f,WOOD,&D,&m);hit(cyl(p,v(0,1.60f,0),.12f,.07f)-.02f,GOLD,&D,&m);
 {float yaw=.52f;V q=v(p.x*cosf(yaw)-p.z*sinf(yaw),p.y,p.x*sinf(yaw)+p.z*cosf(yaw));hit(torus(q,v(0,1.86f,0),.19f,.042f),GOLD,&D,&m);}
 *M=m;return D;}
static float map(V p,int T,int*M){if(T==2)return lantern(p,M);float D=1e9;int m=0;
 hit(cyl(p,v(0,-.07f,0),1.42f,.06f)-.02f,GRASS,&D,&m);
 if(T==0){ // library
  hit(box(p,v(.18f,.06f,0),v(.92f,.08f,.60f),.02f),STONE,&D,&m);
  hit(box(p,v(.18f,.46f,0),v(.82f,.40f,.50f),.02f),WALL,&D,&m);hit(gable(p,v(.18f,.84f,0),.80f,.50f,.42f),WALL,&D,&m);
  hit(roof(p,v(.18f,.86f,0),.94f,.62f,.52f,.055f),ROOF,&D,&m);
  for(int i=0;i<4;i++)hit(cyl(p,v(-.42f+i*.40f,.44f,.53f),.045f,.34f),STONE,&D,&m);
  hit(box(p,v(.18f,.32f,.50f),v(.13f,.24f,.03f),.02f),DOOR,&D,&m);
  hit(box(p,v(-.22f,.44f,.50f),v(.085f,.14f,.015f),.01f),GLOW,&D,&m);hit(box(p,v(.58f,.44f,.50f),v(.085f,.14f,.015f),.01f),GLOW,&D,&m);
  for(int i=0;i<2;i++)hit(box(p,v(1.0f,.46f,-.2f+i*.4f),v(.015f,.14f,.075f),.01f),GLOW,&D,&m);
  hit(cyl(p,v(-.80f,.62f,-.05f),.30f,.62f),STONE,&D,&m);hit(cyl(p,v(-.80f,1.26f,-.05f),.35f,.045f),WALL,&D,&m);
  for(int i=0;i<6;i++){float a=i*1.0472f;hit(cap(p,v(-.80f+.27f*cosf(a),1.30f,-.05f+.27f*sinf(a)),v(-.80f+.27f*cosf(a),1.56f,-.05f+.27f*sinf(a)),.028f),WALL,&D,&m);}
  hit(len(sub(p,v(-.80f,1.44f,-.05f)))-.135f,GLOW,&D,&m);hit(cone(p,v(-.80f,1.57f,-.05f),.40f,.46f),ROOF,&D,&m);hit(len(sub(p,v(-.80f,2.05f,-.05f)))-.05f,GOLD,&D,&m);
  hit(box(p,v(-.80f,.62f,.245f),v(.05f,.11f,.02f),.01f),GLOW,&D,&m);
  for(int k=-1;k<=1;k+=2){V q=sub(p,v(.18f,1.02f,.60f));float c=cosf(.28f*k),s=sinf(.28f*k);V w=v(q.x*c-q.z*s,q.y,q.x*s+q.z*c);hit(box(w,v(.135f*k,0,0),v(.135f,.17f,.022f),.01f),PAGE,&D,&m);hit(box(w,v(.14f*k,-.005f,-.03f),v(.155f,.19f,.012f),.01f),GOLD,&D,&m);}
 }else{ // barracks
  hit(box(p,v(-.10f,.06f,-.10f),v(1.0f,.08f,.60f),.02f),STONE,&D,&m);
  hit(box(p,v(-.10f,.42f,-.10f),v(.90f,.36f,.50f),.02f),TIMBER,&D,&m);hit(gable(p,v(-.10f,.76f,-.10f),.88f,.50f,.46f),TIMBER,&D,&m);
  hit(roof(p,v(-.10f,.78f,-.10f),1.04f,.64f,.58f,.06f),ROOF,&D,&m);
  for(int i=0;i<5;i++)hit(box(p,v(-.98f+i*.44f,.42f,.41f),v(.035f,.38f,.03f),.01f),WOOD,&D,&m);
  hit(box(p,v(-.10f,.34f,.41f),v(.17f,.27f,.03f),.02f),DOOR,&D,&m);
  hit(box(p,v(-.56f,.46f,.41f),v(.10f,.09f,.015f),.01f),GLOW,&D,&m);hit(box(p,v(.38f,.46f,.41f),v(.10f,.09f,.015f),.01f),GLOW,&D,&m);
  hit(discX(p,v(-.10f,.98f,.66f),.19f,.035f)-.01f,WOOD,&D,&m);{float R=sqrtf((p.x+.10f)*(p.x+.10f)+(p.y-.98f)*(p.y-.98f));float q=sqrtf((R-.19f)*(R-.19f)+(p.z-.68f)*(p.z-.68f))-.03f;hit(q,METAL,&D,&m);}hit(len(sub(p,v(-.10f,.98f,.70f)))-.065f,GOLD,&D,&m);
  for(int k=-1;k<=1;k+=2){float X=-.10f+k*.96f;hit(cap(p,v(X,0,.56f),v(X,1.55f,.56f),.022f),WOOD,&D,&m);float w=.02f*sinf((p.x-X)*14);hit(fmaxf(box(p,v(X+.17f,1.36f,.56f+w),v(.16f,.13f,.012f),.005f),-1),CLOTH,&D,&m);hit(len(sub(p,v(X,1.57f,.56f)))-.04f,GOLD,&D,&m);}
  V c=v(.98f,.42f,.62f-.62f);c=v(1.02f,.46f,.10f);hit(discX(p,c,.27f,.05f)-.01f,TARGET,&D,&m);hit(cap(p,v(.86f,0,.02f),v(.98f,.62f,.04f),.025f),WOOD,&D,&m);hit(cap(p,v(1.18f,0,.02f),v(1.06f,.62f,.04f),.025f),WOOD,&D,&m);hit(cap(p,v(1.04f,.49f,.14f),v(1.12f,.56f,.46f),.012f),WOOD,&D,&m);
 }
 float bush[5][3]={{-1.18f,.05f,.45f},{1.15f,.05f,-.55f},{-1.05f,.05f,-.75f},{.72f,.04f,.88f},{-.62f,.04f,1.0f}};
 for(int i=0;i<5;i++){V q=v(bush[i][0],bush[i][1],bush[i][2]);float d=fminf(len(sub(p,q))-.15f,len(sub(p,add(q,v(.13f,-.02f,.05f))))-.11f);hit(d,LEAF,&D,&m);}
 *M=m;return D;}
static V col(int m,int T,V p){float n=.5f+.5f*sinf(p.x*37+p.y*11)*sinf(p.z*29+p.y*23);
 switch(m){case GRASS:return v(.36f+.05f*n,.56f+.05f*n,.24f);case STONE:{float b=fmodf(floorf(p.y*9),2)*.5f;float j=fabsf(sinf((p.x+p.z+b*.2f)*16));float g=(fabsf(p.y*9-roundf(p.y*9))<.07f||j<.09f)?.80f:1;return v(.72f*g,.69f*g,.64f*g);}case WALL:return v(.90f-.04f*n,.82f-.04f*n,.66f);case ROOF:{float t=.86f+.14f*fabsf(sinf(p.y*34));return T==0?v(.16f*t,.46f*t,.50f*t):v(.72f*t,.27f*t,.17f*t);}case WOOD:return v(.42f,.26f,.13f);case TIMBER:{float t=.90f+.10f*fabsf(sinf(p.y*30));return v(.70f*t,.50f*t,.30f*t);}case DOOR:{float t=.85f+.15f*fabsf(sinf(p.x*40));return v(.34f*t,.19f*t,.10f*t);}case GLOW:return v(1,.80f,.38f);case GOLD:return v(.96f,.66f,.18f);case PAGE:{float l=(fmodf(fabsf(p.y*26),1)<.22f)?.82f:1;return v(.98f*l,.94f*l,.82f*l);}case METAL:return v(.55f,.58f,.60f);case TARGET:{float R=sqrtf((p.x-1.02f)*(p.x-1.02f)+(p.y-.46f)*(p.y-.46f));int k=(int)(R/.072f);return k==0?v(.95f,.66f,.18f):k%2?v(.95f,.92f,.84f):v(.17f,.45f,.50f);}case CLOTH:return v(.95f,.62f,.17f);default:return v(.24f+.06f*n,.46f+.08f*n,.20f);}}
void render(int T,int N,float*out){float yaw=.52f,pit=.40f;V F=nrm(v(-sinf(yaw)*cosf(pit),-sinf(pit),-cosf(yaw)*cosf(pit)));V R=nrm(crs(F,v(0,1,0)));V U=crs(R,F);V L=nrm(v(-.45f,.85f,.55f));
 #pragma omp parallel for schedule(dynamic,8)
 for(int j=0;j<N;j++)for(int i=0;i<N;i++){float x=((i+.5f)/N-.5f)*3.05f,y=(.5f-(j+.5f)/N)*3.05f+.62f;V o=add(add(mul(R,x),mul(U,y)),mul(F,-5));float t=2.5f;int m=0,h=0;for(int k=0;k<190;k++){float d=map(add(o,mul(F,t)),T,&m);if(d<.0012f){h=1;break;}t+=d*.7f;if(t>8)break;}
  float*q=out+(j*N+i)*4;q[0]=q[1]=q[2]=q[3]=0;if(!h)continue;V p=add(o,mul(F,t));int e;float E=.002f;V n=nrm(v(map(add(p,v(E,0,0)),T,&e)-map(add(p,v(-E,0,0)),T,&e),map(add(p,v(0,E,0)),T,&e)-map(add(p,v(0,-E,0)),T,&e),map(add(p,v(0,0,E)),T,&e)-map(add(p,v(0,0,-E)),T,&e)));
  float sh=1,tt=.03f;for(int k=0;k<40;k++){float d=map(add(p,add(mul(n,.004f),mul(L,tt))),T,&e);sh=fminf(sh,11*d/tt);if(sh<.02f)break;tt+=cl(d,.02f,.14f);if(tt>3)break;}sh=cl(sh,0,1);
  float ao=0,w=1;for(int k=1;k<=5;k++){float hh=.06f*k;ao+=(hh-map(add(p,mul(n,hh)),T,&e))*w;w*=.65f;}ao=cl(1-1.9f*ao,.25f,1);
  V c=col(m,T,p);float df=cl(dot(n,L),0,1),wr=cl(dot(n,L)*.5f+.5f,0,1);float fr=powf(1-cl(-dot(n,F),0,1),3);V lp=T==0?v(-.80f,1.44f,-.05f):v(-.10f,.5f,.9f);V tl=sub(lp,p);float ld=len(tl);float lg=cl(dot(n,mul(tl,1/ld)),0,1)*.10f/(.10f+ld*ld);
  V r;if(m==GLOW&&T==2){float e=(p.y-.60f)/.42f;float k=cl(1.1f-e*e*.9f,0,1)*cl(-dot(n,F),0,1);r=v(1.f,.50f+.46f*k,.10f+.68f*k*k);}else if(m==GLOW)r=v(1.05f,.86f,.46f);else{r=v(c.x*(1.15f*df*sh+.22f*wr+.34f*ao+lg*1.4f),c.y*(1.05f*df*sh+.22f*wr+.36f*ao+lg*.9f),c.z*(.90f*df*sh+.24f*wr+.42f*ao+lg*.4f));r=mul(r,.45f+.55f*ao);r=add(r,v(.10f*fr*ao,.15f*fr*ao,.17f*fr*ao));}
  q[0]=powf(cl(r.x,0,1),.82f);q[1]=powf(cl(r.y,0,1),.82f);q[2]=powf(cl(r.z,0,1),.82f);q[3]=1;}}
