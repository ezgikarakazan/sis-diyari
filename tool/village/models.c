#include <math.h>
typedef struct{float x,y,z;}V;
#define S static inline
S V v(float x,float y,float z){V r={x,y,z};return r;}
S V add(V a,V b){return v(a.x+b.x,a.y+b.y,a.z+b.z);} S V sub(V a,V b){return v(a.x-b.x,a.y-b.y,a.z-b.z);} S V mul(V a,float s){return v(a.x*s,a.y*s,a.z*s);}
S float dot(V a,V b){return a.x*b.x+a.y*b.y+a.z*b.z;} S float len(V a){return sqrtf(dot(a,a));} S V nrm(V a){return mul(a,1/(len(a)+1e-9f));}
S V crs(V a,V b){return v(a.y*b.z-a.z*b.y,a.z*b.x-a.x*b.z,a.x*b.y-a.y*b.x);}
S float cl(float x,float a,float b){return x<a?a:x>b?b:x;} S float mx(float a,float b){return a>b?a:b;} S float mn(float a,float b){return a<b?a:b;}
S float sm(float a,float b,float k){float h=cl(.5f+.5f*(b-a)/k,0,1);return b+(a-b)*h-k*h*(1-h);}
S V mixv(V a,V b,float t){return add(mul(a,1-t),mul(b,t));}
S V rx(V p,float a){float c=cosf(a),s=sinf(a);return v(p.x,c*p.y-s*p.z,s*p.y+c*p.z);} S V ry(V p,float a){float c=cosf(a),s=sinf(a);return v(c*p.x+s*p.z,p.y,-s*p.x+c*p.z);} S V rz(V p,float a){float c=cosf(a),s=sinf(a);return v(c*p.x-s*p.y,s*p.x+c*p.y,p.z);}
S float cap(V p,V a,V b,float r1,float r2){V pa=sub(p,a),ba=sub(b,a);float h=cl(dot(pa,ba)/dot(ba,ba),0,1);return len(sub(pa,mul(ba,h)))-(r1+(r2-r1)*h);}
S float ell(V p,V c,V r){V q=sub(p,c);V a=v(q.x/r.x,q.y/r.y,q.z/r.z);float k0=len(a);V b=v(a.x/r.x,a.y/r.y,a.z/r.z);return k0*(k0-1)/(len(b)+1e-6f);}
S float box(V p,V c,V b,float r){V q=v(fabsf(p.x-c.x)-b.x+r,fabsf(p.y-c.y)-b.y+r,fabsf(p.z-c.z)-b.z+r);V m=v(mx(q.x,0),mx(q.y,0),mx(q.z,0));return len(m)+mn(mx(q.x,mx(q.y,q.z)),0)-r;}
S float cyl(V p,V c,float R,float h,float r){float a=sqrtf((p.x-c.x)*(p.x-c.x)+(p.z-c.z)*(p.z-c.z))-R+r,b=fabsf(p.y-c.y)-h+r;return mn(mx(a,b),0)+sqrtf(mx(a,0)*mx(a,0)+mx(b,0)*mx(b,0))-r;}
S float cone(V p,V c,float R1,float R2,float h){float q=sqrtf((p.x-c.x)*(p.x-c.x)+(p.z-c.z)*(p.z-c.z)),y=p.y-c.y;float t=cl(y/h,0,1);float R=R1+(R2-R1)*t;return mx((q-R)*.8f,mx(-y,y-h));}
S float tor(V p,V c,float R,float r){float q=sqrtf((p.x-c.x)*(p.x-c.x)+(p.z-c.z)*(p.z-c.z))-R;float y=p.y-c.y;return sqrtf(q*q+y*y)-r;}
S float roof(V p,V c,float L,float W,float H){V q=sub(p,c);float n=sqrtf(H*H+W*W);float a=(fabsf(q.z)*H+q.y*W-W*H)/n;return mx(fabsf(q.x)-L,mx(a,-q.y));}
typedef struct{float d;V c;float sp,gl;}H;
S void put(H*h,float d,V c,float sp,float gl){if(d<h->d){h->d=d;h->c=c;h->sp=sp;h->gl=gl;}}
#define P(d,c) put(h,d,c,.10f,0)
static const V STONE={.70f,.66f,.58f},WOOD={.48f,.29f,.14f},DARK={.27f,.15f,.08f},GRASS={.36f,.60f,.22f},LEAF={.20f,.46f,.14f},AMB={.95f,.62f,.13f},RED={.86f,.24f,.12f},TEAL={.10f,.48f,.52f},CREAM={.90f,.82f,.64f},SOIL={.36f,.21f,.11f},GLOW={1,.80f,.38f},METAL={.62f,.66f,.68f},WHITE={.93f,.90f,.82f};
S void base(V p,H*h){float g=.97f+.05f*(sinf(p.x*22)*sinf(p.z*22)>0);P(cyl(p,v(0,-.07f,0),1.32f,.07f,.05f),mul(GRASS,g));P(cyl(p,v(0,-.12f,0),1.30f,.06f,.03f),mul(GRASS,.62f));}
S void bush(V p,H*h,float x,float z,float r){P(sm(sm(len(sub(p,v(x,r*.6f,z)))-r,len(sub(p,v(x+r*.9f,r*.4f,z+.02f)))-r*.7f,.05f),len(sub(p,v(x-r*.8f,r*.35f,z+.05f)))-r*.62f,.05f),LEAF);}
S void bowl(V p,H*h,float s){ // sign: a bowl
 float q=len(p);float b=mx(mx(q-s,-(q-s*.86f)),p.y);P(b,WHITE);P(mx(q-s*.88f,p.y+.02f),v(.86f,.42f,.12f));P(tor(p,v(0,0,0),s*.95f,s*.07f),TEAL);P(cyl(p,v(0,-s,0),s*.45f,s*.10f,.01f),TEAL);P(cap(p,v(-s*.2f,-.02f,0),v(s*.9f,s*1.05f,-s*.1f),.022f,.018f),WOOD);}
static void canteen(V p,H*h){base(p,h);
 P(box(p,v(-.1f,.05f,-.15f),v(.98f,.05f,.60f),.02f),STONE);
 V w=mul(CREAM,.96f+.06f*(sinf(p.y*46)>.6f));P(box(p,v(-.1f,.36f,-.15f),v(.88f,.30f,.50f),.02f),w);
 V rc=mul(AMB,.80f+.20f*fabsf(sinf((p.y+fabsf(p.z+.15f)*.2f)*36)));P(roof(p,v(-.1f,.62f,-.15f),1.02f,.70f,.50f)-.01f,rc);
 for(int i=-1;i<=1;i+=2)P(cap(p,v(-.1f+.8f*i,.1f,.36f),v(-.1f+.8f*i,.64f,.36f),.04f,.04f),WOOD);
 P(box(p,v(-.1f,.30f,.35f),v(.13f,.22f,.03f),.02f),DARK);P(len(sub(p,v(-.02f,.30f,.39f)))-.018f,AMB);
 for(int i=0;i<4;i++){float x=(float[]){-.72f,-.42f,.22f,.52f}[i];P(box(p,v(x,.40f,.345f),v(.105f,.12f,.02f),.02f),WOOD);put(h,box(p,v(x,.40f,.358f),v(.08f,.095f,.02f),.01f),GLOW,0,.75f);}
 put(h,box(p,v(.775f,.40f,-.15f),v(.02f,.11f,.09f),.01f),GLOW,0,.75f);
 P(box(p,v(-.68f,1.02f,-.35f),v(.10f,.32f,.10f),.02f),mul(STONE,.9f));P(box(p,v(-.68f,1.35f,-.35f),v(.13f,.04f,.13f),.02f),mul(STONE,.75f));
 for(int i=0;i<3;i++)P(len(sub(p,v(-.68f+.09f*i,1.46f+.13f*i,-.35f)))-(.08f+.025f*i),v(.86f,.87f,.86f));
 V q=rx(sub(p,v(.1f,1.02f,.20f)),-.25f);bowl(q,h,.21f);
 // table
 P(box(p,v(.42f,.24f,.82f),v(.36f,.025f,.13f),.015f),WOOD);for(int i=-1;i<=1;i+=2)P(box(p,v(.42f+.27f*i,.11f,.82f),v(.03f,.12f,.10f),.01f),mul(WOOD,.8f));
 P(box(p,v(.42f,.12f,1.05f),v(.36f,.02f,.05f),.01f),WOOD);P(box(p,v(.42f+.27f,.05f,1.05f),v(.02f,.06f,.04f),.01f),DARK);P(box(p,v(.42f-.27f,.05f,1.05f),v(.02f,.06f,.04f),.01f),DARK);
 for(int i=0;i<3;i++){V c=v(.18f+.24f*i,.285f,.82f);P(i==1?ell(p,c,v(.09f,.05f,.055f)):cone(p,sub(c,v(0,.015f,0)),.035f,.06f,.045f),i==1?v(.78f,.47f,.18f):TEAL);}
 bush(p,h,-1.05f,.35f,.12f);bush(p,h,-.55f,.72f,.11f);bush(p,h,1.05f,.10f,.13f);}
static void mill(V p,H*h,float a){base(p,h);
 float st=.93f+.07f*(sinf(p.y*30)>.7f);P(cone(p,v(0,0,0),.52f,.36f,1.12f),mul(STONE,st));P(cyl(p,v(0,.05f,0),.58f,.06f,.02f),mul(STONE,.8f));
 P(tor(p,v(0,1.12f,0),.37f,.045f),WOOD);V rc=mul(v(.32f,.24f,.62f),.80f+.20f*fabsf(sinf(p.y*32)));P(cone(p,v(0,1.12f,0),.48f,.03f,.55f),rc);P(len(sub(p,v(0,1.69f,0)))-.055f,AMB);
 P(box(p,v(0,.24f,.47f),v(.13f,.23f,.05f),.03f),DARK);P(len(sub(p,v(.07f,.24f,.53f)))-.018f,AMB);
 put(h,box(p,v(.0f,.72f,.405f),v(.075f,.09f,.03f),.02f),GLOW,0,.75f);put(h,len(sub(p,v(.43f,.55f,.08f)))-.075f,GLOW,0,.75f);
 P(cap(p,v(0,1.14f,.2f),v(0,1.14f,.62f),.045f,.045f),WOOD);P(len(sub(p,v(0,1.14f,.64f)))-.07f,AMB);
 V q=rz(sub(p,v(0,1.14f,.60f)),-a);for(int i=0;i<4;i++){V k=rz(q,i*1.5707963f);P(box(k,v(0,.40f,0),v(.022f,.40f,.018f),.008f),WOOD);float t=box(k,v(.105f,.47f,-.01f),v(.10f,.29f,.008f),.004f);P(t,mul(WHITE,.86f+.14f*(sinf(k.y*40)>-.7f)));}
 for(int i=0;i<3;i++){V c=v((float[]){-.62f,-.80f,-.70f}[i],(float[]){.13f,.12f,.30f}[i],(float[]){.62f,.42f,.52f}[i]);P(sm(ell(p,c,v(.12f,.14f,.11f)),len(sub(p,add(c,v(0,.14f,0))))-.03f,.05f),mul(CREAM,.9f));}
 bush(p,h,.85f,.55f,.13f);bush(p,h,.95f,-.2f,.12f);bush(p,h,-.95f,-.15f,.13f);}
static void plane(V p,H*h,float a){ // flies towards +x
 V body=TEAL;float f=sm(ell(p,v(.12f,0,0),v(.52f,.20f,.19f)),cap(p,v(0,.0f,0),v(-.82f,.09f,0),.17f,.05f),.08f);if(fabsf(p.y+.02f)<.035f)body=AMB;P(f,body);
 P(cyl(rz(sub(p,v(.62f,0,0)),1.5708f),v(0,0,0),.155f,.05f,.02f),METAL);P(ell(p,v(.70f,0,0),v(.09f,.06f,.06f)),RED);
 V q=rx(sub(p,v(.735f,0,0)),a);put(h,box(q,v(0,0,0),v(.012f,.36f,.032f),.01f),WOOD,.2f,0);
 for(int i=0;i<2;i++){float y=i?.36f:-.13f;V w=mul(AMB,.90f+.10f*(sinf(p.z*22)>0));float d=box(p,v(.18f,y,0),v(.19f,.022f,.95f),.02f);P(d,fabsf(fabsf(p.z)-.80f)<.10f?RED:w);}
 for(int i=-1;i<=1;i+=2)for(int j=0;j<2;j++){float x=j?.30f:.06f;P(cap(p,v(x,-.12f,.62f*i),v(x,.36f,.62f*i),.014f,.014f),DARK);P(cap(p,v(x,.12f,.10f*i),v(x,.36f,.16f*i),.014f,.014f),DARK);}
 P(box(p,v(-.80f,.11f,0),v(.12f,.016f,.32f),.014f),AMB);{V t=sub(p,v(-.82f,.26f,0));P(mx(box(t,v(0,0,0),v(.13f,.17f,.016f),.014f),(t.x*.7f+t.y*.7f)-.13f),RED);}
 for(int i=-1;i<=1;i+=2){V c=v(.30f,-.36f,.19f*i);V k=rx(sub(p,c),1.5708f);P(cyl(k,v(0,0,0),.095f,.03f,.02f),DARK);P(cyl(k,v(0,0,0),.04f,.035f,.01f),AMB);P(cap(p,v(.26f,-.14f,.10f*i),c,.018f,.018f),METAL);}
 // pilot
 P(ell(p,v(-.17f,.17f,0),v(.13f,.06f,.11f)),DARK);P(len(sub(p,v(-.16f,.29f,0)))-.105f,v(.93f,.70f,.53f));P(mx(len(sub(p,v(-.17f,.30f,0)))-.118f,-(p.y-.29f+.4f*(p.x+.17f))),v(.45f,.24f,.11f));for(int i=-1;i<=1;i+=2)put(h,len(sub(p,v(-.065f,.31f,.045f*i)))-.038f,GLOW,.8f,.3f);
 P(cap(p,v(-.24f,.20f,.03f),v(-.52f,.28f,.05f),.04f,.03f),AMB);}
static void crate(V p,H*h,int chute){V k=sub(p,v(0,-.45f,0));k=ry(k,.5f);float e=.26f;int lat=fabsf(fabsf(k.x)-e)<.05f&&fabsf(k.z)>e-.05f;(void)lat;
 P(box(k,v(0,0,0),v(e-.02f,e-.02f,e-.02f),.01f),mul(v(.74f,.48f,.23f),.88f+.12f*(sinf(k.y*38)>-.75f)));
 for(int a=-1;a<=1;a+=2)for(int b=-1;b<=1;b+=2){P(box(k,v(e*a,0,e*b),v(.04f,e+.02f,.04f),.01f),WOOD);P(box(k,v(0,e*a,e*b),v(e,.04f,.04f),.01f),WOOD);P(box(k,v(e*b,e*a,0),v(.04f,.04f,e),.01f),WOOD);}
 // sprout sign
 V q=sub(k,v(0,-.02f,e));P(cap(q,v(0,-.10f,.0f),v(0,.03f,.0f),.018f,.018f),LEAF);P(ell(rz(q,-.7f),v(.0f,.09f,0),v(.04f,.08f,.02f)),GRASS);P(ell(rz(q,.7f),v(.0f,.09f,0),v(.04f,.08f,.02f)),GRASS);
 if(chute){V c=v(0,.34f,0);V r=sub(p,c);float R=len(r);float an=atan2f(r.z,r.x);float d=mx(fabsf(ell(p,c,v(.72f,.52f,.72f)))-.02f,-(r.y+.02f+.05f*fabsf(sinf(an*4))));(void)R;P(d*.8f,((int)floorf((an+3.14159f)/(6.28318f/8)))&1?AMB:WHITE);
  for(int i=0;i<6;i++){float t=i*1.0472f+.3f;P(cap(p,v(.68f*cosf(t),.36f,.68f*sinf(t)),v(0,-.16f,0),.010f,.010f),CREAM);}}}
S void leaf(V p,H*h,V a,float yaw,float el,float L,float w,V c){V q=ry(sub(p,a),yaw);q=rz(q,-el);P(ell(q,v(L*.5f,0,0),v(L*.5f,w*.28f,w))*.8f,c);}
static void crop(V p,H*h,int kind,int st){V g=v(.30f,.58f,.16f),g2=v(.22f,.48f,.13f);
 if(st==0){for(int i=0;i<3;i++){V a=v((float[]){-.38f,.05f,.42f}[i],0,(float[]){.1f,-.12f,.16f}[i]);P(cap(p,a,add(a,v(0,.22f,0)),.022f,.018f),g);leaf(p,h,add(a,v(0,.20f,0)),.4f,.6f,.22f,.075f,v(.42f,.70f,.22f));leaf(p,h,add(a,v(0,.20f,0)),3.5f,.6f,.22f,.075f,g);}return;}
 float s=st==1?.62f:1;
 for(int i=0;i<3;i++){V a=v((float[]){-.42f,.02f,.44f}[i],0,(float[]){.12f,-.14f,.16f}[i]);
 if(kind==0){for(int k=0;k<5;k++){float t=k*1.2566f+i;V b=add(a,v(.10f*cosf(t),0,.10f*sinf(t))),e=add(b,v(.10f*cosf(t),.72f*s,.10f*sinf(t)));V c=st==2?v(.86f,.62f,.18f):g;P(cap(p,b,e,.016f,.013f),c);if(st==2){V n=nrm(sub(e,b));for(int j=0;j<4;j++)P(ell(p,add(e,mul(n,.055f*j)),v(.045f,.045f,.045f)),v(.95f,.68f+.03f*(j&1),.18f));}}}
 else if(kind==1){if(st==2)P(sm(ell(p,add(a,v(0,.04f,0)),v(.12f,.15f,.12f)),len(sub(p,add(a,v(0,.12f,0))))-.06f,.04f),v(.96f,.45f,.08f));for(int k=0;k<6;k++){float t=k*1.0472f+i;V b=add(a,v(0,st==2?.14f:.0f,0));leaf(p,h,b,t,1.05f,.46f*s,.05f,k&1?g:g2);}}
 else if(kind==2){P(cap(p,a,add(a,v(0,.86f*s,0)),.022f,.022f),WOOD);for(int k=0;k<7;k++){float t=k*2.4f+i;leaf(p,h,add(a,v(0,(.14f+.10f*k)*s,0)),t,.25f,.26f*s+.03f,.085f,k&1?g:g2);}if(st==2)for(int k=0;k<4;k++){float t=k*1.9f+i*.8f+.6f;put(h,len(sub(p,add(a,v(.15f*cosf(t),.24f+.15f*k,.13f*sinf(t)+.05f))))-.085f,v(.90f,.15f,.08f),.5f,0);}}
 else{V e=add(a,v(0,.92f*s,.02f));P(cap(p,a,e,.030f,.024f),g2);for(int k=0;k<4;k++)leaf(p,h,add(a,v(0,(.2f+.14f*k)*s,0)),k*2.2f+i,.35f,.28f*s,.09f,g);if(st==2){V q=sub(p,add(e,v(.02f,.05f,.06f)));q=rx(ry(q,-.45f),-.25f);for(int k=0;k<12;k++){V r=rz(q,k*.5236f);P(ell(r,v(0,.17f,0),v(.05f,.11f,.018f))*.8f,v(1,.76f,.10f));}P(ell(q,v(0,0,.01f),v(.12f,.12f,.045f)),mul(DARK,1.2f));}else P(len(sub(p,e))-.07f,g);}
 }}
static void soil(V p,H*h){float d=box(p,v(0,-.02f,0),v(.92f,.09f,.52f),.07f);d-=.030f*sinf(p.x*21+.6f*sinf(p.z*4))*cl(p.y*10+.3f,0,1);float n=.90f+.10f*sinf(p.x*47+p.z*31)*sinf(p.z*53);P(d*.7f,mul(SOIL,n));
 for(int i=0;i<14;i++){float x=-1.0f+i*.154f;P(box(p,v(x,.02f,.58f),v(.055f,.10f,.03f),.02f),mul(WOOD,.95f+.1f*(i&1)));}for(int i=0;i<8;i++){float z=-.54f+i*.154f;P(box(p,v(1.0f,.02f,z),v(.03f,.10f,.055f),.02f),mul(WOOD,.9f+.1f*(i&1)));P(box(p,v(-1.0f,.02f,z),v(.03f,.10f,.055f),.02f),WOOD);}
 for(int i=0;i<14;i++)P(box(p,v(-1.0f+i*.154f,.02f,-.58f),v(.055f,.10f,.03f),.02f),mul(WOOD,.8f));}
static void can(V p,H*h){V c=TEAL;put(h,cone(p,v(0,-.32f,0),.34f,.27f,.52f),c,.5f,0);P(tor(p,v(0,.20f,0),.27f,.03f),AMB);P(tor(p,v(0,-.30f,0),.34f,.035f),AMB);put(h,cyl(p,v(0,.17f,0),.25f,.02f,.01f),v(.35f,.70f,.90f),.8f,.2f);
 put(h,cap(p,v(.25f,-.18f,0),v(.66f,.26f,0),.065f,.045f),c,.5f,0);{V q=rz(sub(p,v(.70f,.30f,0)),.82f);P(cyl(q,v(0,0,0),.12f,.035f,.02f),AMB);}
 V q=sub(p,v(-.20f,.16f,0));float R=sqrtf(q.x*q.x+q.y*q.y)-.27f;P(mx(sqrtf(R*R+q.z*q.z)-.035f,-(-q.x+q.y*.8f+.05f)),AMB);}
static void sack(V p,H*h,int kind){V c=mul(v(.80f,.62f,.36f),.94f+.06f*(sinf(p.x*70)*sinf(p.y*70)>0));float d=sm(ell(p,v(0,-.12f,0),v(.40f,.38f,.32f)),cyl(p,v(0,.22f,0),.22f,.14f,.05f),.14f);P(d,c);P(tor(p,v(0,.19f,0),.235f,.03f),kind==0?AMB:kind==1?v(.96f,.45f,.08f):kind==2?v(.90f,.15f,.08f):v(1,.80f,.12f));
 P(ell(p,v(0,.36f,0),v(.20f,.07f,.20f)),mul(DARK,1.3f));for(int i=0;i<9;i++){float t=i*2.4f,r=.035f*sqrtf(i)*1.4f;P(ell(p,v(r*cosf(t),.42f,r*sinf(t)),v(.045f,.03f,.035f)),kind==0?v(.92f,.70f,.28f):kind==1?v(.66f,.42f,.20f):kind==2?v(.93f,.85f,.62f):v(.18f,.16f,.15f));}
 V k=sub(p,v(.0f,-.08f,.31f));put(h,box(k,v(0,0,0),v(.21f,.19f,.03f),.02f),WHITE,.1f,0);k.z-=.05f;
 if(kind==0){P(cap(k,v(0,-.13f,0),v(0,.0f,0),.014f,.014f),v(.80f,.55f,.12f));for(int i=0;i<3;i++)for(int j=-1;j<=1;j+=2)P(ell(k,v(.035f*j,-.02f+.05f*i,0),v(.03f,.035f,.025f)),AMB);P(ell(k,v(0,.13f,0),v(.026f,.04f,.025f)),AMB);}
 else if(kind==1){P(cap(k,v(0,.04f,0),v(0,-.12f,0),.06f,.012f),v(.96f,.45f,.08f));for(int j=-1;j<=1;j++)P(cap(k,v(0,.08f,0),v(.05f*j,.15f,0),.016f,.012f),LEAF);}
 else if(kind==2){put(h,ell(k,v(0,-.01f,0),v(.11f,.10f,.05f)),v(.90f,.15f,.08f),.5f,0);for(int j=-1;j<=1;j++)P(cap(k,v(0,.09f,.02f),v(.06f*j,.12f,.02f),.016f,.01f),LEAF);}
 else{for(int i=0;i<10;i++){V r=rz(k,i*.6283f);P(ell(r,v(0,.10f,0),v(.03f,.055f,.02f)),v(1,.76f,.10f));}P(ell(k,v(0,0,.01f),v(.075f,.075f,.035f)),DARK);}}
static void board(V p,H*h){for(int i=-1;i<=1;i+=2)P(cap(p,v(.46f*i,-.75f,0),v(.46f*i,.62f,0),.05f,.05f),WOOD);P(box(p,v(0,.10f,0),v(.55f,.42f,.04f),.02f),mul(v(.60f,.38f,.19f),.88f+.12f*(sinf(p.y*24)>-.8f)));
 V rc=mul(RED,.82f+.18f*fabsf(sinf(p.y*40)));P(roof(p,v(0,.56f,0),.70f,.22f,.20f),rc);
 V q=rz(sub(p,v(-.25f,.14f,.05f)),.10f);P(box(q,v(0,0,0),v(.20f,.25f,.012f),.01f),WHITE);for(int i=0;i<4;i++)P(box(q,v(0,.13f-.08f*i,.012f),v(i==3?.08f:.14f,.012f,.006f),.004f),mul(DARK,1.5f));P(len(sub(q,v(0,.21f,.02f)))-.03f,RED);
 q=rz(sub(p,v(.26f,.06f,.05f)),-.12f);P(box(q,v(0,0,0),v(.19f,.21f,.012f),.01f),mul(CREAM,1.05f));P(cyl(rx(sub(q,v(0,-.01f,.015f)),1.5708f),v(0,0,0),.10f,.012f,.008f),AMB);P(len(sub(q,v(0,.17f,.02f)))-.03f,TEAL);
 P(ell(p,v(-.46f,-.76f,.02f),v(.18f,.07f,.14f)),GRASS);P(ell(p,v(.46f,-.76f,.02f),v(.18f,.07f,.14f)),GRASS);}
#include "animals.c"
#include "buildings.c"
#include "giant.c"
#include "rooms.c"
/* ground of the village */
S float hf(float x,float z){float d=-z;float a=.10f*sinf(x*.55f+1)*sinf(z*.4f)+.05f*sinf(x*1.3f+z*.9f);float k=cl((d-3.2f)/6,0,1);k=k*k*(3-2*k);return a*(.25f+k)+k*(1.15f+.75f*sinf(x*.33f+.8f)+.45f*sinf(x*.71f+z*.22f+2));}
S float hs(int a,int b){float s=sinf(a*127.1f+b*311.7f)*43758.5453f;return s-floorf(s);}
S float path(float x,float z){float c=.16f*sinf(x*.8f)-1.0f;float d1=fabsf(z-c)-.26f;float cx=.9f*sinf(z*.35f+.4f)-.2f;float d2=z<c?fabsf(x-cx)-.20f*(1-cl((-z)/16,0,.6f)):9;return mn(d1,d2);}
static void village(V p,H*h){float g=hf(p.x,p.z);float pa=path(p.x,p.z);float t=cl(-pa*9+.5f,0,1);
 V gr=mixv(v(.34f,.56f,.20f),v(.55f,.62f,.24f),.5f+.5f*sinf(p.x*1.7f+p.z*1.1f)*sinf(p.z*1.9f-p.x*.6f));{float nn=hs((int)floorf(p.x*9),(int)floorf(p.z*9))*.03f+.03f*sinf(p.x*5.3f+2*sinf(p.z*3.1f))*sinf(p.z*6.1f+sinf(p.x*2.3f));gr=mul(gr,.97f+nn*(p.z>-6));}
 if(p.z<-5.5f){int a=(int)floorf(p.x*.55f+p.z*.12f),b=(int)floorf(p.z*.45f);float r=hs(a,b);V f=r<.25f?v(.86f,.68f,.25f):r<.45f?v(.50f,.64f,.24f):r<.6f?v(.70f,.56f,.30f):gr;gr=mixv(gr,f,.75f);}
 V so=mul(v(.80f,.66f,.44f),.97f+.03f*sinf(p.x*11)*sinf(p.z*13));put(h,(p.y-g+.012f*t)*.7f,mixv(gr,so,t),.02f,0);
 // trees
 int cx=(int)floorf(p.x/1.7f),cz=(int)floorf(p.z/1.7f);float far=1e9f;for(int i=-1;i<=1;i++)for(int j=-1;j<=1;j++){int a=cx+i,b=cz+j;float r=hs(a,b);float x=(a+.25f+.5f*hs(a+7,b))*1.7f,z=(b+.25f+.5f*hs(a,b+9))*1.7f;if(z>-4.3f||r>.62f||path(x,z)<.5f)continue;float y=hf(x,z),s=.42f+.35f*hs(a+3,b+5);V q=sub(p,v(x,y,z));if(q.x*q.x+q.z*q.z>1.6f)continue;
  P(cap(q,v(0,0,0),v(0,s*.6f,0),.06f*s*1.6f,.05f*s),WOOD);if(r<.25f){P(cone(q,v(0,s*.4f,0),s*.55f,0,s*1.0f),v(.12f,.36f,.20f));P(cone(q,v(0,s*.95f,0),s*.42f,0,s*.9f),v(.15f,.41f,.22f));}else{V c=r<.34f?v(.86f,.52f,.14f):v(.25f,.50f,.16f);P(sm(sm(len(sub(q,v(0,s*1.05f,0)))-s*.52f,len(sub(q,v(s*.4f,s*.85f,s*.1f)))-s*.36f,.1f),len(sub(q,v(-s*.38f,s*.8f,s*.12f)))-s*.34f,.1f),c);}}
 put(h,mx(1.3f*1e9f<far?0:.45f,0),v(0,0,0),0,0);
 // fence
 if(p.z<-3.6f&&p.z>-4.4f){float zz=-3.95f;float y=hf(p.x,zz);float x=p.x-roundf(p.x/.62f)*.62f;float pp=path(p.x,zz);if(pp>.15f){P(box(v(x,p.y-y,p.z-zz),v(0,.16f,0),v(.035f,.20f,.035f),.02f),WOOD);P(box(v(x,p.y-y,p.z-zz),v(0,.24f,0),v(.33f,.025f,.018f),.01f),mul(WOOD,1.15f));P(box(v(x,p.y-y,p.z-zz),v(0,.12f,0),v(.33f,.025f,.018f),.01f),mul(WOOD,1.05f));}}
}
static void scene(V p,H*h,int id,float a){h->d=1e9f;switch(id){case 0:canteen(p,h);break;case 1:mill(p,h,a);break;case 2:plane(p,h,a);break;case 3:crate(p,h,1);break;case 4:crate(add(p,v(0,-.45f,0)),h,0);break;case 5:soil(p,h);break;case 6:can(p,h);break;case 7:board(p,h);break;case 9:village(p,h);break;case 30:chicken(p,h,a);break;case 31:sheep(p,h,a);break;case 32:hive(p,h);break;case 33:fox(p,h);break;case 34:owl(p,h);break;case 35:market(p,h);break;case 36:pen(p,h,0);break;case 50:fountain(p,h);break;case 51:flowers(p,h);break;case 52:flags(p,h);break;case 53:park(p,h);break;case 54:lamp(p,h);break;case 8:bakery(p,h);break;case 10:school(p,h);break;case 11:lab(p,h);break;case 78:lab3(p,h);break;case 60:border(p,h);break;case 61:masts(p,h);break;case 62:scoop(p,h);break;case 63:giant(p,h,a);break;case 64:chest(p,h,a);break;case 70:library3(p,h);break;case 71:barracks3(p,h);break;case 72:canteen3(p,h);break;case 73:mill3(p,h);break;case 74:bakery3(p,h);break;case 75:school3(p,h);break;case 76:gear(p,h,a);break;case 77:spine(p,h,a);break;case 47:loaf(p,h,v(0,0,0),1);break;case 40:case 41:case 42:case 43:case 44:case 45:case 46:good(p,h,id-40);break;default:if(id>=20&&id<24)sack(p,h,id-20);else if(id>=100)crop(p,h,(id-100)/10,(id-100)%10);}}
S float dd(V p,int id,float a){H h;scene(p,&h,id,a);return h.d;}
/* yaw, pitch; orthographic with centre (cx, cy) and height sc, or perspective from height cy when persp > 0 */
void render(int id,float a,float yaw,float pit,float cx,float cy,float sc,float persp,int W,int Hh,float*out){
 V F=nrm(v(-sinf(yaw)*cosf(pit),-sinf(pit),-cosf(yaw)*cosf(pit)));V R=nrm(crs(F,v(0,1,0)));V U=crs(R,F);V L=nrm(v(-.45f,.78f,.55f)),RIM=nrm(v(.6f,.35f,-.8f));
 #pragma omp parallel for schedule(dynamic,8)
 for(int j=0;j<Hh;j++)for(int i=0;i<W;i++){float sx=((i+.5f)-W*.5f)/Hh*sc,sy=(.5f-(j+.5f)/Hh)*sc;V o,D;float t=0,tm=9;if(persp>0){o=v(cx,cy,persp);D=nrm(add(F,add(mul(R,sx),mul(U,sy))));tm=40;}else{o=add(add(mul(R,sx+cx),mul(U,sy+cy)),mul(F,-4));D=F;}
  float*q=out+(j*W+i)*4;q[0]=q[1]=q[2]=q[3]=0;int ok=0;int N=persp>0?260:150;for(int k=0;k<N;k++){float d=dd(add(o,mul(D,t)),id,a);if(d<.0011f*(1+t*.25f)){ok=1;break;}t+=d*.85f;if(t>tm)break;}
  if(!ok){if(persp>0){float k=cl(D.y*3.2f,0,1);V c=mixv(v(.86f,.90f,.84f),v(.30f,.62f,.84f),powf(k,.7f));float u=D.x/(D.y+.18f),w=1/(D.y+.18f);float n=sinf(u*1.7f+w*1.1f)*.5f+sinf(u*3.9f-w*2.3f+1)*.28f+sinf(u*8.1f+w*5)*.12f;c=mixv(c,v(1,1,.97f),cl(n-.25f,0,.6f)*cl(D.y*9,0,1));q[0]=c.x;q[1]=c.y;q[2]=c.z;q[3]=1;}continue;}
  V p=add(o,mul(D,t));H h;scene(p,&h,id,a);float E=.0018f*(1+t*.12f);V n=nrm(v(dd(add(p,v(E,0,0)),id,a)-dd(add(p,v(-E,0,0)),id,a),dd(add(p,v(0,E,0)),id,a)-dd(add(p,v(0,-E,0)),id,a),dd(add(p,v(0,0,E)),id,a)-dd(add(p,v(0,0,-E)),id,a)));
  float sh=1,tt=.03f;for(int k=0;k<30;k++){float d=dd(add(p,mul(L,tt)),id,a);sh=mn(sh,10*d/tt);if(sh<.02f)break;tt+=cl(d,.02f,.16f);if(tt>2.2f)break;}sh=cl(sh,0,1);
  float ao=0,w=1;for(int k=1;k<=4;k++){float hh=.05f*k;ao+=(hh-dd(add(p,mul(n,hh)),id,a))*w;w*=.65f;}ao=cl(1-2.2f*ao,.25f,1);
  float df=cl(dot(n,L),0,1),wr=cl(dot(n,L)*.5f+.5f,0,1),fr=powf(1-cl(-dot(n,D),0,1),3);V hv=nrm(sub(L,D));float sp=powf(cl(dot(n,hv),0,1),26)*h.sp;float rm=cl(dot(n,RIM),0,1)*fr*.6f;V c=h.c;V r;
  r.x=c.x*(1.10f*df*sh+.22f*wr+.36f*ao);r.y=c.y*(1.03f*df*sh+.23f*wr+.38f*ao);r.z=c.z*(.90f*df*sh+.26f*wr+.44f*ao);r=mul(r,.45f+.55f*ao);r=add(r,v(.35f*rm+sp*sh,.45f*rm+sp*sh,.45f*rm+sp*sh));if(h.gl>0)r=mixv(r,mul(c,1.02f),h.gl);
  if(persp>0){float f=1-expf(-mx(0,t-7)*.055f);r=mixv(r,v(.80f,.87f,.84f),f);}
  q[0]=powf(cl(r.x,0,1),.82f);q[1]=powf(cl(r.y,0,1),.82f);q[2]=powf(cl(r.z,0,1),.82f);q[3]=1;}}
