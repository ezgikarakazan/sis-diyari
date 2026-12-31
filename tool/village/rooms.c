// The insides of the village buildings, seen from the open front of a room.
S float hash(float x,float y){float s=sinf(x*127.1f+y*311.7f)*43758.5453f;return s-floorf(s);}
#define BX(x,y,z,a,b,c,r) box(p,v(x,y,z),v(a,b,c),r)
S V grain(V c,float u,float w){return mul(c,.93f+.07f*sinf(u*9+2.2f*sinf(w*2.3f))+.03f*sinf(u*41+w*5));}
// planks or tiles below, a wall behind and one at each side
static void shell(V p,H*h,V wall,V wood,int tiles){
 {float k=floorf(p.x/.42f),g=fabsf(p.x/.42f-k-.5f)>.475f;V c=grain(mul(wood,.88f+.20f*hash(k,floorf(p.z/2.1f+hash(k,3)*2))),p.x*2.2f,p.z);if(tiles){float a=floorf(p.x/.62f),b=floorf(p.z/.62f);g=fabsf(p.x/.62f-a-.5f)>.47f||fabsf(p.z/.62f-b-.5f)>.47f;c=mul(STONE,.80f+.22f*hash(a,b));}P(p.y,g?mul(c,.62f):c);}
 {float r=floorf(p.y/.30f),x=p.x/.62f+.5f*fmodf(r,2);float g=fabsf(p.y/.30f-r-.5f)>.46f||fabsf(x-floorf(x)-.5f)>.475f;V c=tiles?mul(wall,(g?.80f:.93f+.12f*hash(floorf(x),r))):mul(wall,.97f+.03f*sinf(p.x*3+p.y*2));P(p.z+2.f,c);
  float r2=floorf(p.y/.30f),z=p.z/.62f+.5f*fmodf(r2,2);float g2=fabsf(p.y/.30f-r2-.5f)>.46f||fabsf(z-floorf(z)-.5f)>.475f;V e=tiles?mul(wall,(g2?.76f:.88f+.12f*hash(floorf(z),r2))):mul(wall,.93f);P(3.75f-fabsf(p.x),e);}
 P(BX(0,.10f,-1.97f,3.8f,.10f,.05f,.015f),mul(wood,.62f));P(box(v(fabsf(p.x),p.y,p.z),v(3.72f,.10f,0),v(.05f,.10f,4),.015f),mul(wood,.62f));
 for(int i=-1;i<=1;i++)P(BX(2.35f*i,3.02f,-.4f,.11f,.12f,1.9f,.03f),grain(mul(wood,.60f),p.y*4,p.z));
 P(BX(0,2.86f,-1.90f,3.8f,.10f,.10f,.03f),grain(mul(wood,.66f),p.y*4,p.x));}
static void window3(V p,H*h,float x,float y,float w,float hh){V q=sub(p,v(x,y,-1.98f));P(mx(box(q,v(0,0,0),v(w+.10f,hh+.10f,.09f),.03f),-box(q,v(0,0,.05f),v(w,hh,.12f),.01f)),WOOD);float t=(q.y+hh)/(2*hh);V sky=t<.36f+.10f*sinf(q.x*5+x)?mixv(v(.42f,.66f,.26f),v(.58f,.76f,.36f),cl(t*3,0,1)):mixv(v(.90f,.96f,.90f),v(.46f,.76f,.93f),t);put(h,box(q,v(0,0,0),v(w,hh,.05f),0),sky,0,.95f);P(box(q,v(0,0,.05f),v(.022f,hh,.025f),.005f),WOOD);P(box(q,v(0,0,.05f),v(w,.022f,.025f),.005f),WOOD);P(box(q,v(0,-hh-.12f,.12f),v(w+.16f,.035f,.12f),.015f),mul(WOOD,1.2f));}
static void hanging(V p,H*h,float x,float z){P(cap(p,v(x,2.45f,z),v(x,3,z),.012f,.012f),DARK);put(h,ell(p,v(x,2.26f,z),v(.12f,.15f,.12f)),v(1,.84f,.46f),.2f,.95f);P(cone(p,v(x,2.36f,z),.17f,.03f,.11f),v(.22f,.24f,.28f));P(cyl(p,v(x,2.11f,z),.09f,.03f,.01f),v(.22f,.24f,.28f));}
static void rug(V p,H*h,float x,float z,float a,float b,V c){V q=sub(p,v(x,.012f,z));float r=sqrtf(q.x*q.x/(a*a)+q.z*q.z/(b*b));float d=mx((r-1)*mn(a,b),fabsf(q.y)-.014f);P(d*.8f,r>.86f?CREAM:r>.74f?AMB:mul(c,.94f+.08f*(sinf(atan2f(q.z/b,q.x/a)*14)>0)));}
static void books(V p,H*h,V c,float w,float hh,float s){ // one row, standing on y=c.y
 V q=sub(p,c);float d=box(q,v(0,hh*.5f,0),v(w,hh*.55f,.17f),0);if(d>.12f){P(d,RED);return;}
 float u=(q.x+w)/.085f,k=floorf(u);if(k<0)k=0;float n=floorf(2*w/.085f);if(k>n-1)k=n-1;for(int o=-1;o<=1;o++){float kk=k+o;if(kk<0||kk>n-1||hash(kk,s)>.93f)continue;float x=-w+(kk+.5f)*.085f,t=hh*(.62f+.36f*hash(kk,s+7));int m=(int)(hash(kk,s+3)*6);V e=m==0?RED:m==1?TEAL:m==2?AMB:m==3?v(.32f,.26f,.56f):m==4?v(.22f,.46f,.24f):v(.58f,.34f,.20f);float b=q.y/t;if(fabsf(b-.78f)<.035f||fabsf(b-.22f)<.03f)e=AMB;P(box(q,v(x,t*.5f,0),v(.037f,t*.5f,.13f),.012f),e);}}
static void shelf(V p,H*h,float x,float z,float w,float y1,int rows,int full){V W=mul(WOOD,1.12f);float H1=y1/rows;P(mx(BX(x,y1*.5f+.06f,z,w,y1*.5f+.06f,.24f,.02f),-BX(x,y1*.5f+.06f,z+.10f,w-.06f,y1*.5f,.26f,.01f)),grain(W,p.y*4+p.x*3,p.z));P(BX(x,y1+.14f,z,w+.07f,.045f,.29f,.02f),mul(W,1.12f));
 for(int i=0;i<rows;i++){float y=.09f+H1*i;P(BX(x,y,z,w-.04f,.026f,.22f,.008f),mul(W,.95f));if(full)books(p,h,v(x,y+.026f,z+.04f),w-.09f,H1*.82f,x*3+i*5.3f);}}
static void flour(V p,H*h,float x,float z,float s){V q=mul(sub(p,v(x,0,z)),1/s);float d=sm(ell(q,v(0,.26f,0),v(.27f,.30f,.23f)),cyl(q,v(0,.55f,0),.10f,.07f,.04f),.10f);P(d*s,mul(CREAM,.92f+.07f*sinf(q.y*50)*sinf(q.x*50)));P(tor(q,v(0,.50f,0),.105f,.022f)*s,WOOD);put(h,box(q,v(0,.27f,.225f),v(.085f,.085f,.03f),.02f)*s,AMB,0,0);}
static void table(V p,H*h,float x,float y,float z,float a,float b){P(BX(x,y,z,a,.045f,b,.02f),grain(mul(WOOD,1.35f),p.z*3,p.x));V q=v(fabsf(p.x-x),p.y,fabsf(p.z-z));P(box(q,v(a-.10f,y*.5f,b-.09f),v(.045f,y*.5f,.045f),.012f),WOOD);P(BX(x,y-.12f,z,a-.10f,.05f,b-.09f,.01f),mul(WOOD,.9f));}
static void barrel(V p,H*h,float x,float z,float s){V q=mul(sub(p,v(x,.36f*s,z)),1/s);float r=.25f-.16f*q.y*q.y;float d=mx(sqrtf(q.x*q.x+q.z*q.z)-r,fabsf(q.y)-.36f);float a=atan2f(q.z,q.x)*3;P(d*s*.8f,mul(mul(WOOD,1.25f),fabsf(a-roundf(a))<.06f?.7f:1));P((mx(sqrtf(q.x*q.x+q.z*q.z)-r-.012f,fabsf(fabsf(q.y)-.21f)-.03f))*s*.8f,mul(METAL,.6f));}
static void library3(V p,H*h){shell(p,h,v(.52f,.66f,.62f),v(.66f,.42f,.22f),0);
 shelf(p,h,-2.72f,-1.72f,.92f,2.45f,5,1);shelf(p,h,2.72f,-1.72f,.92f,2.45f,5,1);
 shelf(p,h,0,-1.72f,1.42f,2.45f,3,0); // the upper two rows are left empty for the topics
 books(p,h,v(0,.116f,-1.68f),1.33f,.66f,9);
 hanging(p,h,-1.30f,-.6f);hanging(p,h,1.30f,-.6f);rug(p,h,0,.55f,1.75f,.85f,v(.70f,.20f,.18f));
 // lectern
 {V q=sub(p,v(-1.75f,0,.35f));P(cyl(q,v(0,.05f,0),.26f,.05f,.03f),WOOD);P(cyl(q,v(0,.42f,0),.06f,.36f,.02f),mul(WOOD,1.15f));V r=rx(sub(q,v(0,.86f,.02f)),-.55f);P(box(r,v(0,0,0),v(.40f,.03f,.28f),.02f),mul(WOOD,1.2f));P(box(r,v(0,.0f,.27f),v(.40f,.06f,.03f),.015f),WOOD);
  for(int i=-1;i<=1;i+=2)P(ell(r,v(.155f*i,.05f,0),v(.17f,.045f,.21f)),fabsf(r.z-floorf(r.z/.05f)*.05f-.025f)<.008f&&fabsf(r.x*i-.155f)<.11f?mul(WHITE,.72f):WHITE);}
 // desk with the word book, a quill and a candle
 table(p,h,1.85f,.72f,.35f,.62f,.34f);{V r=sub(p,v(1.78f,.78f,.36f));P(box(r,v(0,.01f,0),v(.27f,.025f,.19f),.015f),RED);for(int i=-1;i<=1;i+=2)P(ell(r,v(.125f*i,.045f,0),v(.13f,.035f,.165f)),WHITE);
  V c=sub(p,v(2.28f,.77f,.26f));P(cyl(c,v(0,.02f,0),.08f,.02f,.01f),AMB);P(cyl(c,v(0,.12f,0),.035f,.10f,.012f),WHITE);put(h,ell(c,v(0,.28f,0),v(.028f,.06f,.028f)),v(1,.80f,.30f),0,1);
  V k=sub(p,v(1.36f,.77f,.24f));P(cyl(k,v(0,.05f,0),.055f,.05f,.02f),v(.18f,.20f,.34f));P(cap(k,v(0,.08f,0),v(.14f,.34f,-.02f),.010f,.012f),WHITE);P(ell(rz(sub(k,v(.11f,.29f,-.02f)),.5f),v(0,0,0),v(.035f,.11f,.012f)),TEAL);}
 // armchair in the reading corner
 {V q=ry(sub(p,v(0,0,.35f)),0);V C=v(.16f,.46f,.44f);P(BX(0,.25f,.30f,.44f,.13f,.36f,.08f),mul(C,1.1f));P(sm(BX(0,.62f,-.02f,.46f,.44f,.12f,.11f),len(sub(p,v(0,.98f,-.02f)))-.22f,.15f),C);for(int i=-1;i<=1;i+=2)P(BX(.47f*i,.34f,.28f,.10f,.25f,.38f,.09f),mul(C,.92f));P(BX(0,.42f,.32f,.35f,.07f,.32f,.06f),v(.93f,.72f,.30f));for(int i=-1;i<=1;i+=2)P(len(sub(q,v(.36f*i,.07f,.20f)))-.08f,DARK);}
 {V q=sub(p,v(-3.05f,.02f,-.55f));for(int i=0;i<4;i++)P(box(ry(sub(q,v(.02f*(i&1),.05f+.09f*i,0)),.35f*i),v(0,0,0),v(.24f,.04f,.17f),.012f),i==0?TEAL:i==1?RED:i==2?AMB:v(.32f,.26f,.56f));}}
static void shieldw(V p,H*h,float x,float y,float r,V c){V q=rx(sub(p,v(x,y,-1.90f)),1.5708f);P(ell(q,v(0,0,0),v(r,.07f,r)),sqrtf(q.x*q.x+q.z*q.z)>r*.66f?c:sqrtf(q.x*q.x+q.z*q.z)>r*.48f?CREAM:TEAL);P(tor(q,v(0,0,0),r*.95f,.030f),AMB);P(len(sub(q,v(0,.06f,0)))-r*.20f,AMB);}
static void barracks3(V p,H*h){shell(p,h,v(.74f,.68f,.58f),v(.62f,.40f,.22f),1);
 // banners
 for(int i=-1;i<=1;i+=2){V q=sub(p,v(1.05f*i,2.05f,-1.92f));float c=q.y+.62f-fabsf(q.x)*.5f;P(mx(box(q,v(0,0,0),v(.27f,.66f,.02f),.005f),-c),fabsf(q.x)>.21f?AMB:i<0?RED:TEAL);P(cap(q,v(-.36f,.66f,.03f),v(.36f,.66f,.03f),.028f,.028f),WOOD);put(h,box(rz(sub(q,v(0,.12f,.02f)),.785f),v(0,0,0),v(.10f,.10f,.02f),.02f),AMB,.3f,.3f);}
 shieldw(p,h,0,2.02f,.42f,v(.62f,.18f,.14f));for(int i=-1;i<=1;i+=2)P(cap(p,v(-.62f*i,1.45f,-1.93f),v(.62f*i,2.62f,-1.93f),.026f,.026f),mul(WOOD,1.3f));
 // rack with lantern staffs and shields
 P(BX(-2.55f,.92f,-1.72f,.85f,.045f,.10f,.02f),WOOD);P(BX(-2.55f,.12f,-1.70f,.85f,.06f,.18f,.02f),WOOD);for(int i=-1;i<=1;i+=2)P(BX(-2.55f+.82f*i,.62f,-1.74f,.05f,.62f,.07f,.02f),mul(WOOD,.9f));
 for(int i=0;i<4;i++){float x=-3.15f+.40f*i;P(cap(p,v(x,.15f,-1.62f),v(x,1.62f,-1.76f),.024f,.022f),mul(WOOD,1.35f));put(h,box(p,v(x,1.72f,-1.75f),v(.06f,.08f,.06f),.02f),GLOW,.2f,.9f);P(cone(p,v(x,1.80f,-1.75f),.10f,.01f,.08f),DARK);}
 // straw target
 {V q=sub(p,v(2.45f,1.12f,-1.25f));for(int i=-1;i<=1;i+=2)P(cap(q,v(.18f*i,.55f,-.12f),v(.52f*i,-1.10f,.10f),.04f,.045f),WOOD);P(cap(q,v(0,.5f,-.15f),v(0,-1.1f,-.55f),.04f,.04f),WOOD);V r=rx(q,1.5708f);float a=sqrtf(r.x*r.x+r.z*r.z);P(cyl(r,v(0,0,0),.66f,.10f,.05f),r.y>.03f||r.y<-.03f?(a<.13f?AMB:a<.27f?RED:a<.41f?WHITE:a<.54f?TEAL:v(.84f,.68f,.34f)):v(.80f,.62f,.30f));
  P(cap(q,v(.06f,.04f,.08f),v(.22f,.16f,.62f),.012f,.012f),WOOD);P(cap(q,v(-.20f,-.18f,.08f),v(-.10f,-.10f,.62f),.012f,.012f),WOOD);P(ell(q,v(.22f,.16f,.60f),v(.035f,.035f,.08f)),RED);P(ell(q,v(-.10f,-.10f,.60f),v(.035f,.035f,.08f)),TEAL);}
 barrel(p,h,-3.15f,-.35f,1);barrel(p,h,3.25f,-.20f,.9f);P(BX(-1.45f,.22f,-1.55f,.34f,.20f,.22f,.03f),mul(WOOD,1.2f));P(BX(-1.45f,.22f,-1.52f,.05f,.22f,.23f,.01f),METAL);
 // helmets on a shelf
 P(BX(0,1.02f,-1.78f,.92f,.035f,.18f,.015f),WOOD);for(int i=-1;i<=1;i++){V q=sub(p,v(.55f*i,1.06f,-1.74f));P(mx(len(q)-.17f,-q.y),METAL);P(cyl(q,v(0,.015f,0),.20f,.018f,.01f),mul(METAL,.8f));P(len(sub(q,v(0,.18f,0)))-.035f,AMB);}
 rug(p,h,0,.45f,1.7f,.75f,TEAL);hanging(p,h,-1.8f,-.4f);hanging(p,h,1.8f,-.4f);}
static void canteen3(V p,H*h){shell(p,h,v(.92f,.78f,.54f),v(.68f,.44f,.23f),0);
 // hearth
 {V q=sub(p,v(0,0,-1.62f));float g=fabsf(q.y/.22f-floorf(q.y/.22f)-.5f)>.45f;V st=mul(STONE,(g?.72f:.92f)+.10f*hash(floorf(q.x/.35f),floorf(q.y/.22f)));P(mx(BX(0,1.0f,-1.70f,.95f,1.0f,.42f,.04f),-mx(sqrtf(q.x*q.x+mx(q.y-.62f,0)*mx(q.y-.62f,0))-.62f,-.62f+fabsf(q.z-.25f))),st);P(BX(0,2.02f,-1.62f,1.08f,.07f,.50f,.03f),mul(WOOD,1.1f));P(BX(0,2.5f,-1.75f,.60f,.50f,.30f,.03f),st);
  put(h,ell(q,v(0,.16f,.02f),v(.36f,.16f,.16f)),v(1,.42f,.10f),0,1);for(int i=0;i<5;i++)put(h,cone(q,v(-.26f+.13f*i,.14f,.02f),.09f,.005f,.26f+.10f*((i*3)%4)*.5f),i&1?v(1,.74f,.20f):v(1,.50f,.12f),0,1);for(int i=-1;i<=1;i+=2)P(cap(q,v(-.36f*i,.07f,.10f),v(.36f*i,.10f,.06f),.055f,.055f),DARK);
  P(mx(ell(q,v(0,.80f,.08f),v(.32f,.26f,.28f)),q.y-.92f),v(.20f,.21f,.25f));P(tor(q,v(0,.92f,.08f),.27f,.032f),v(.28f,.29f,.33f));P(cyl(q,v(0,.89f,.08f),.25f,.02f,.01f),v(.86f,.44f,.14f));P(cap(q,v(-.60f,1.16f,.08f),v(.60f,1.16f,.08f),.022f,.022f),METAL);}
 // shelves with plates and jars
 for(int s=-1;s<=1;s+=2)for(int j=0;j<2;j++){float x=2.35f*s,y=1.35f+.62f*j;P(BX(x,y,-1.80f,.85f,.035f,.18f,.012f),mul(WOOD,1.1f));for(int i=0;i<4;i++){float px=x-.60f+.40f*i;if((i+j+(s>0))&1){V q=rx(sub(p,v(px,y+.20f,-1.86f)),1.35f);P(cyl(q,v(0,0,0),.165f,.018f,.01f),sqrtf(q.x*q.x+q.z*q.z)>.12f?TEAL:WHITE);}else{V q=sub(p,v(px,y+.13f,-1.78f));P(cyl(q,v(0,0,0),.095f,.12f,.03f),i==0?RED:i==2?AMB:v(.42f,.62f,.30f));P(cyl(q,v(0,.13f,0),.10f,.025f,.01f),WOOD);}}}

 // strings of garlic and peppers
 for(int s=-1;s<=1;s+=2)for(int i=0;i<5;i++)P(len(sub(p,v(1.32f*s+.03f*(i&1),2.62f-.14f*i,-1.86f)))-.068f,s<0?WHITE:RED);
 // two round tables for the shared meal, with stools
 for(int s=-1;s<=1;s+=2){V q=sub(p,v(1.72f*s,0,.30f));P(cyl(q,v(0,.70f,0),.98f,.05f,.025f),grain(mul(WOOD,1.4f),p.z*3,p.x));P(cyl(q,v(0,.34f,0),.12f,.34f,.03f),WOOD);P(cyl(q,v(0,.05f,0),.42f,.05f,.03f),WOOD);P(cyl(q,v(0,.755f,0),.70f,.008f,.004f),s<0?v(.30f,.58f,.80f):v(.92f,.58f,.28f));

  for(int i=-1;i<=1;i+=2){V r=sub(q,v(.62f*i,0,.98f));P(cyl(r,v(0,.36f,0),.19f,.04f,.02f),mul(WOOD,1.25f));P(cyl(r,v(0,.17f,0),.05f,.17f,.01f),WOOD);}}
 flour(p,h,-3.30f,-1.35f,1);flour(p,h,-2.85f,-1.45f,.85f);barrel(p,h,3.25f,-1.35f,1);hanging(p,h,-1.72f,.1f);hanging(p,h,1.72f,.1f);}
static void mill3(V p,H*h){shell(p,h,v(.86f,.76f,.58f),v(.64f,.42f,.23f),0);
 window3(p,h,-2.75f,1.95f,.42f,.44f);
 // frame for the gears, which turn on top of the picture
 for(int i=-1;i<=1;i+=2)P(BX(1.95f*i,1.30f,-1.86f,.09f,1.55f,.10f,.02f),mul(WOOD,.95f));P(BX(0,1.60f,-1.88f,1.95f,.08f,.08f,.02f),WOOD);
 // millstones, their shaft and the bin
 {V q=sub(p,v(2.55f,0,.10f));P(cyl(q,v(0,.24f,0),.80f,.24f,.04f),grain(mul(WOOD,1.1f),atan2f(q.z,q.x)*3,q.y));P(cyl(q,v(0,.60f,0),.68f,.12f,.05f),mul(STONE,.90f+.08f*(sinf(atan2f(q.z,q.x)*16)>0)));P(cyl(q,v(0,.83f,0),.62f,.10f,.05f),mul(STONE,1.08f));P(cyl(q,v(0,1.7f,0),.075f,.85f,.02f),WOOD);P(cone(q,v(0,.93f,0),.16f,.34f,.30f),mul(WOOD,1.3f));P(ell(q,v(0,1.20f,0),v(.29f,.09f,.29f)),AMB);
  P(box(rz(sub(q,v(-.82f,.42f,.15f)),.5f),v(0,0,0),v(.20f,.025f,.14f),.01f),WOOD);P(ell(q,v(-1.02f,.10f,.15f),v(.28f,.17f,.24f)),WHITE);}
 flour(p,h,-3.15f,-.95f,1.15f);flour(p,h,-2.60f,-1.15f,1);flour(p,h,-2.85f,-.35f,.95f);P(ell(p,v(-2.05f,.02f,-.55f),v(.34f,.10f,.22f)),WHITE);
 {V q=sub(p,v(3.30f,0,-1.55f));for(int i=-1;i<=1;i+=2)P(cap(q,v(.20f*i,0,.1f),v(.20f*i,2.7f,-.25f),.035f,.035f),WOOD);for(int i=0;i<7;i++)P(cap(q,v(-.2f,.3f+.36f*i,.06f-.046f*i),v(.2f,.3f+.36f*i,.06f-.046f*i),.025f,.025f),mul(WOOD,1.2f));}
 hanging(p,h,-1.35f,.1f);hanging(p,h,1.2f,.1f);}
static void bakery3(V p,H*h){shell(p,h,v(.95f,.80f,.66f),v(.70f,.46f,.26f),0);
 // brick oven
 {V q=sub(p,v(-2.35f,0,-1.45f));float r=floorf(q.y/.15f),x=q.x/.32f+.5f*fmodf(r,2);float g=fabsf(q.y/.15f-r-.5f)>.43f||fabsf(x-floorf(x)-.5f)>.46f;V b=g?v(.72f,.62f,.52f):mul(v(.76f,.38f,.25f),.88f+.24f*hash(floorf(x),r));
  float o=mx(sqrtf(q.x*q.x+mx(q.y-.95f,0)*mx(q.y-.95f,0))-.52f,.72f-q.y);P(mx(sm(box(q,v(0,.55f,0),v(1.15f,.55f,.62f),.05f),mx(ell(q,v(0,1.0f,0),v(1.10f,.95f,.62f)),.9f-q.y),.05f),-mx(o,-(q.z-.02f))),b);put(h,mx(box(q,v(0,1.0f,-.02f),v(.55f,.48f,.05f),.02f),0),v(1,.50f,.14f),0,.95f);P(ell(q,v(0,.76f,.18f),v(.46f,.07f,.20f)),v(1,.62f,.20f));P(BX(-2.35f,.68f,-.78f,.68f,.04f,.12f,.015f),STONE);P(BX(-2.35f,2.45f,-1.55f,.28f,.60f,.24f,.03f),b);
}
 // shelves with bread
 for(int j=0;j<3;j++){float y=.95f+.62f*j;P(BX(2.35f,y,-1.76f,1.05f,.035f,.22f,.012f),mul(WOOD,1.15f));for(int i=0;i<4;i++){V c=v(1.62f+.49f*i,y+.13f,-1.68f);if((i+j)%3==2){V q=rx(sub(p,add(c,v(0,.05f,0))),1.25f);P(tor(q,v(0,0,0),.13f,.055f),v(.82f,.50f,.20f));}else loaf(p,h,c,.46f);}}
 for(int i=-1;i<=1;i+=2)P(BX(2.35f+1.0f*i,1.30f,-1.84f,.045f,1.25f,.10f,.015f),WOOD);
 window3(p,h,0,1.95f,.55f,.46f);
 // counter across the front
 P(BX(0,.86f,.75f,3.7f,.06f,.46f,.025f),grain(mul(WOOD,1.5f),p.z*3,p.x));P(BX(0,.42f,.80f,3.6f,.42f,.36f,.02f),fabsf(p.x/.72f-roundf(p.x/.72f))<.03f?mul(WOOD,.7f):mul(v(.80f,.52f,.40f),1));
 loaf(p,h,v(-2.75f,1.04f,.80f),.62f);loaf(p,h,v(-2.20f,1.02f,.95f),.50f);P(ell(p,v(2.65f,.93f,.85f),v(.46f,.10f,.26f)),WHITE);{V q=sub(p,v(2.05f,1.0f,.62f));P(cap(rz(q,.12f),v(-.30f,0,0),v(.30f,0,0),.075f,.075f),mul(WOOD,1.4f));P(cap(rz(q,.12f),v(-.44f,0,0),v(.44f,0,0),.030f,.030f),RED);}
 flour(p,h,1.05f,-1.45f,1);flour(p,h,-.75f,-1.50f,.95f);hanging(p,h,-1.2f,-.5f);hanging(p,h,1.2f,-.5f);}
static void school3(V p,H*h){shell(p,h,v(.95f,.86f,.62f),v(.70f,.46f,.26f),0);
 window3(p,h,-2.65f,1.62f,.55f,.58f);window3(p,h,2.65f,1.62f,.55f,.58f);
 // letters and shapes along the wall, below the big board
 P(BX(0,1.36f,-1.95f,1.75f,.03f,.05f,.01f),WOOD);for(int i=-3;i<=3;i++){V q=sub(p,v(.48f*i,1.12f,-1.93f));V c=i%3==0?RED:(i+3)%3==1?TEAL:AMB;P(box(q,v(0,0,0),v(.18f,.18f,.012f),.01f),WHITE);float d=(i+6)%3==0?len(v(q.x,q.y,0))-.10f:(i+6)%3==1?mx(fabsf(q.x),fabsf(q.y))-.09f:mx(fabsf(q.x)*.87f+q.y*.5f-.05f,-q.y-.08f);P(mx(d,fabsf(q.z)-.022f)*.8f,c);}
 // low shelf with a globe, books and an abacus
 shelf(p,h,-2.75f,-1.72f,.80f,.62f,1,1);{V q=sub(p,v(-2.95f,.78f,-1.65f));P(cyl(q,v(0,.02f,0),.13f,.02f,.01f),WOOD);P(cap(q,v(0,.02f,0),v(0,.12f,0),.02f,.02f),WOOD);V r=ry(q,.6f);P(len(sub(q,v(0,.32f,0)))-.20f,sinf(r.x*17+2)+sinf(r.y*15)+sinf(r.z*13+r.y*8)>.55f?v(.42f,.66f,.28f):v(.26f,.58f,.82f));}
 shelf(p,h,2.75f,-1.72f,.80f,.62f,1,1);{V q=sub(p,v(2.75f,1.02f,-1.66f));for(int i=-1;i<=1;i+=2)P(box(q,v(.36f*i,0,0),v(.03f,.25f,.05f),.01f),WOOD);for(int i=0;i<3;i++){float y=-.14f+.14f*i;P(cap(q,v(-.36f,y,0),v(.36f,y,0),.010f,.010f),METAL);for(int k=0;k<5;k++)P(len(sub(q,v(-.27f+.105f*k+(k>i+1?.10f:0),y,0)))-.052f,i==0?RED:i==1?AMB:TEAL);}P(box(q,v(0,.24f,0),v(.39f,.03f,.05f),.01f),WOOD);}
 // desks
 for(int s=-1;s<=1;s+=2){table(p,h,2.05f*s,.62f,.20f,.62f,.30f);V q=sub(p,v(2.05f*s,.67f,.20f));P(box(ry(q,.2f*s),v(-.20f,.02f,0),v(.17f,.018f,.13f),.008f),s<0?TEAL:RED);P(cyl(q,v(.30f,.06f,-.08f),.05f,.06f,.01f),AMB);for(int i=0;i<3;i++)P(cap(q,v(.28f+.02f*i,.08f,-.08f),v(.25f+.05f*i,.24f,-.08f),.010f,.010f),i==0?RED:i==1?TEAL:LEAF);P(BX(2.05f*s,.36f,.72f,.55f,.03f,.13f,.015f),mul(WOOD,1.25f));for(int i=-1;i<=1;i+=2)P(BX(2.05f*s+.45f*i,.17f,.72f,.03f,.17f,.10f,.01f),WOOD);}
 rug(p,h,0,.35f,1.05f,.62f,TEAL);hanging(p,h,-1.35f,-.3f);hanging(p,h,1.35f,-.3f);}
// a wooden gear seen from the front, with a pointer so that turns can be counted
static void gear(V p,H*h,float n){float a=atan2f(p.y,p.x),r=sqrtf(p.x*p.x+p.y*p.y);float R=1;float u=a/6.2831853f*n;u=fabsf(u-roundf(u))/n*6.2831853f*R;float tooth=mx(mx(u-1.55f/n*1.02f+(r-R)*.45f,fabsf(r-R)-1.35f/n),fabsf(p.z)-.10f);float rim=mx(fabsf(r-R*.86f)-.12f,fabsf(p.z)-.12f);P(sm(tooth,rim,.02f)*.7f,grain(mul(WOOD,1.45f),r*6,a*3));for(int i=0;i<3;i++){float b=i*1.0472f;V q=rz(p,-b);P(box(q,v(0,0,0),v(R*.80f,.075f,.07f),.02f),mul(WOOD,1.1f));}V q=rx(p,1.5708f);P(cyl(q,v(0,0,0),.20f,.16f,.03f),mul(METAL,.9f));P(cyl(q,v(0,.10f,0),.09f,.10f,.02f),DARK);put(h,len(sub(p,v(0,R*.86f,.14f)))-.075f,RED,.4f,.3f);}
static void spine(V p,H*h,float a){int m=(int)(a+.5f);V c=m==0?RED:m==1?v(.10f,.52f,.58f):m==2?v(.40f,.28f,.66f):v(.96f,.70f,.16f);float r=box(p,v(0,.5f,0),v(.135f,.5f,.30f),.05f);float b=p.y;P(r,(fabsf(b-.84f)<.022f||fabsf(b-.16f)<.022f||fabsf(b-.79f)<.010f||fabsf(b-.21f)<.010f)?(m==3?RED:AMB):c);if(m==3)star(p,h,v(0,.5f,.30f),.24f,0);else put(h,box(rz(sub(p,v(0,.5f,.29f)),.785f),v(0,0,0),v(.05f,.05f,.02f),.01f),CREAM,.2f,0);}
// the laboratory: a clear wall and a long bench, where the experiments are drawn
static void lab3(V p,H*h){shell(p,h,v(.80f,.90f,.86f),v(.60f,.42f,.26f),1);
 for(int s=-1;s<=1;s+=2){shelf(p,h,3.05f*s,-1.72f,.62f,2.35f,4,0);for(int j=0;j<4;j++)for(int i=0;i<3;i++){float x=3.05f*s-.36f+.36f*i,y=.14f+.575f*j;V k=(i+j)%4==0?RED:(i+j)%4==1?TEAL:(i+j)%4==2?AMB:v(.50f,.34f,.72f);if((i*2+j+(s>0))%3)flask(p,h,v(x,y,-1.60f),.72f,k);else{P(cyl(p,v(x,y+.13f,-1.60f),.12f,.13f,.02f),k);P(cyl(p,v(x,y+.28f,-1.60f),.09f,.03f,.01f),WOOD);}}}
 // star chart high on the wall
 P(BX(0,2.62f,-1.96f,1.55f,.27f,.03f,.02f),v(.14f,.22f,.40f));for(int i=0;i<9;i++)star(p,h,v(-1.3f+.325f*i,2.62f+.13f*sinf(i*2.3f),-1.93f),.07f+.03f*(i%3),0);
 // bench
 P(BX(0,.70f,-.35f,2.35f,.05f,.52f,.02f),grain(mul(WOOD,1.5f),p.z*3,p.x));P(BX(0,.35f,-.40f,2.22f,.32f,.42f,.02f),fabsf(p.x/.74f-roundf(p.x/.74f))<.025f?mul(WOOD,.7f):v(.30f,.58f,.56f));for(int i=-2;i<=2;i++)P(len(sub(p,v(.74f*i+.37f,.42f,.04f)))-.035f,AMB);
 hanging(p,h,-1.9f,-.2f);hanging(p,h,1.9f,-.2f);}
