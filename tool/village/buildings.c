// The bakery and what buildings gain with their second and third level.
static void loaf(V p,H*h,V c,float s){V q=mul(sub(p,c),1/s);float d=sm(ell(q,v(0,0,0),v(.40f,.22f,.23f)),ell(q,v(0,.05f,0),v(.34f,.22f,.20f)),.08f);V k=v(.84f,.52f,.20f);for(int i=-1;i<=1;i++){V r=ry(sub(q,v(.20f*i,.20f,0)),.5f);if(box(r,v(0,0,0),v(.030f,.09f,.17f),.02f)<0)k=v(.97f,.83f,.55f);}put(h,d*s*.9f,k,.25f,0);}
static void star(V p,H*h,V c,float s,float yaw){V q=ry(sub(p,c),-yaw);float a=atan2f(q.x,q.y),r=sqrtf(q.x*q.x+q.y*q.y);a=fabsf(a-roundf(a/1.2566371f)*1.2566371f);float e=r*cosf(a)*.588f+r*sinf(a)*.809f;put(h,mx(e-s*.36f,fabsf(q.z)+r*.18f-s*.24f)*.6f,v(1,.74f,.16f),.7f,.25f);}
static void bakery(V p,H*h){base(p,h);V Br=v(.80f,.50f,.36f);
 P(box(p,v(-.2f,.05f,-.15f),v(.90f,.05f,.60f),.02f),STONE);
 V w=mul(CREAM,.96f+.05f*(sinf(p.y*46)>.6f));P(box(p,v(-.2f,.38f,-.15f),v(.80f,.32f,.50f),.02f),w);
 V rc=mul(v(.72f,.30f,.44f),.80f+.20f*fabsf(sinf((p.y+fabsf(p.z+.15f)*.2f)*36)));P(roof(p,v(-.2f,.66f,-.15f),.94f,.70f,.52f)-.01f,rc);
 for(int i=0;i<4;i++)P(box(p,v((i&1)?.60f:-1.0f,.38f,(i&2)?.35f:-.65f),v(.045f,.33f,.045f),.01f),WOOD);
 P(box(p,v(-.62f,.31f,.355f),v(.13f,.23f,.03f),.02f),DARK);P(len(sub(p,v(-.54f,.31f,.395f)))-.018f,AMB);
 // shop window with loaves under a striped awning
 put(h,box(p,v(.10f,.40f,.35f),v(.34f,.16f,.02f),.02f),GLOW,0,.7f);P(box(p,v(.10f,.24f,.42f),v(.40f,.025f,.10f),.015f),WOOD);
 for(int i=0;i<3;i++)loaf(p,h,v(-.14f+.24f*i,.31f,.43f),.27f);
 {V q=rx(sub(p,v(.10f,.66f,.46f)),-.55f);int k=(int)floorf((q.x+1)/.13f);P(box(q,v(0,0,0),v(.44f,.018f,.17f),.012f),k&1?WHITE:RED);}
 // chimney and smoke
 P(box(p,v(-.70f,1.10f,-.35f),v(.10f,.32f,.10f),.02f),Br);P(box(p,v(-.70f,1.43f,-.35f),v(.13f,.04f,.13f),.02f),mul(STONE,.75f));
 for(int i=0;i<3;i++)P(len(sub(p,v(-.70f+.09f*i,1.54f+.12f*i,-.35f)))-(.075f+.025f*i),v(.88f,.88f,.86f));
 // stone oven
 {V q=sub(p,v(.88f,0,.52f));float d=mx(ell(q,v(0,.10f,0),v(.32f,.44f,.32f)),-q.y);V f=ry(q,-.55f);d=mx(d,-mx(box(f,v(0,.17f,.30f),v(.12f,.10f,.22f),.05f),-1));P(d,mul(Br,.86f+.14f*(sinf(q.y*42)>-.6f)));put(h,len(sub(f,v(0,.13f,.12f)))-.10f,v(1,.52f,.12f),0,.9f);P(box(f,v(0,.05f,.33f),v(.17f,.03f,.07f),.01f),STONE);P(cyl(q,v(0,.58f,0),.07f,.10f,.02f),mul(STONE,.8f));}
 loaf(rx(sub(p,v(-.02f,1.04f,.20f)),-.75f),h,v(0,0,0),.62f);
 for(int i=0;i<2;i++){V c=v(-1.02f+.22f*i,.13f,.62f+.10f*i);P(sm(ell(p,c,v(.12f,.14f,.11f)),len(sub(p,add(c,v(0,.14f,0))))-.03f,.05f),mul(CREAM,.95f));}
 bush(p,h,-.35f,.88f,.11f);bush(p,h,1.05f,-.25f,.13f);}
// second level: a flower border with two lanterns along the front
static void border(V p,H*h){float yaw=.55f;for(int i=-6;i<=6;i++){float t=1.5708f-yaw+i*.155f;V c=v(1.17f*cosf(t),0,1.17f*sinf(t));V q=sub(p,c);if(len(q)>.5f){P(len(q)-.3f,LEAF);continue;}
  if(i==-6||i==6){P(cyl(q,v(0,.03f,0),.09f,.04f,.02f),STONE);P(cap(q,v(0,0,0),v(0,.34f,0),.028f,.024f),v(.22f,.26f,.30f));put(h,ell(q,v(0,.43f,0),v(.085f,.10f,.085f)),GLOW,.2f,.9f);P(cone(q,v(0,.51f,0),.12f,.02f,.08f),v(.22f,.26f,.30f));continue;}
  if(i==0)continue;P(sm(len(sub(q,v(0,.05f,0)))-.095f,len(sub(q,v(.05f,.06f,.03f)))-.08f,.04f),v(.30f,.58f,.20f));V k=(i+6)%3==0?RED:(i+6)%3==1?v(.99f,.80f,.18f):v(.72f,.44f,.92f);for(int j=0;j<4;j++){float a=j*1.7f+i;P(len(sub(q,v(.065f*cosf(a),.13f+.02f*(j&1),.065f*sinf(a))))-.034f,j==0?WHITE:k);}}}
// third level: tall masts with stars and a string of pennants behind
static void masts(V p,H*h){float yaw=.55f;V R=v(cosf(yaw),0,-sinf(yaw)),B=v(-sinf(yaw),0,-cosf(yaw));for(int i=-1;i<=1;i+=2){V c=add(mul(R,1.10f*i),mul(B,.45f));P(cyl(p,add(c,v(0,.05f,0)),.10f,.05f,.02f),STONE);P(cap(p,c,add(c,v(0,1.42f,0)),.036f,.030f),WOOD);star(p,h,add(c,v(0,1.56f,0)),.36f,yaw);}
 V q=v(dot(p,R),p.y,dot(p,B)-.45f);for(int i=0;i<8;i++){float x0=-1.06f+.265f*i,x1=x0+.265f,s0=.12f*(1-powf(x0/1.06f,2)),s1=.12f*(1-powf(x1/1.06f,2));P(cap(q,v(x0,1.36f-s0,0),v(x1,1.36f-s1,0),.010f,.010f),CREAM);float xm=(x0+x1)/2,s=.12f*(1-powf(xm/1.06f,2));V k=sub(q,v(xm,1.35f-s,0));float t=cl(-k.y/.22f,0,1);P(mx(mx(fabsf(k.x)-.095f*(1-t),fabsf(k.z)-.012f),mx(k.y,-k.y-.22f))*.8f,i%4==0?RED:i%4==1?AMB:i%4==2?TEAL:v(.55f,.36f,.80f));}}
// a measuring scoop full of flour
static void scoop(V p,H*h){P(mx(cyl(p,v(0,0,0),.42f,.30f,.04f),-cyl(p,v(0,.10f,0),.37f,.30f,.02f)),v(.80f,.50f,.24f));P(tor(p,v(0,.29f,0),.40f,.03f),AMB);put(h,ell(p,v(0,.24f,0),v(.38f,.20f,.38f)),mul(WHITE,1.06f+.03f*sinf(p.x*30)*sinf(p.z*30)),.05f,.1f);P(cap(p,v(.42f,.18f,0),v(.86f,.24f,0),.05f,.06f),WOOD);P(tor(p,v(0,-.12f,0),.42f,.02f),AMB);}
static void school(V p,H*h){base(p,h);V W=v(.93f,.80f,.60f),R=v(.20f,.42f,.72f);
 P(box(p,v(0,.05f,-.15f),v(1.02f,.05f,.62f),.02f),STONE);
 P(box(p,v(0,.38f,-.15f),v(.92f,.32f,.50f),.02f),mul(W,.97f+.04f*(sinf(p.y*46)>.6f)));
 P(roof(p,v(0,.66f,-.15f),1.06f,.70f,.48f)-.01f,mul(R,.82f+.18f*fabsf(sinf((p.y+fabsf(p.z+.15f)*.2f)*36))));
 // porch with the door, a clock above it and the bell tower
 P(box(p,v(0,.50f,.42f),v(.25f,.46f,.22f),.02f),mul(W,1.05f));{V q=ry(sub(p,v(0,.94f,.28f)),1.5708f);P(roof(q,v(0,0,0),.44f,.34f,.30f)-.01f,R);}
 P(box(p,v(0,.27f,.63f),v(.12f,.22f,.03f),.02f),DARK);P(len(sub(p,v(.07f,.27f,.67f)))-.018f,AMB);
 {V q=rx(sub(p,v(0,.74f,.65f)),1.5708f);P(cyl(q,v(0,0,0),.125f,.02f,.01f),AMB);P(cyl(q,v(0,.014f,0),.100f,.02f,.01f),WHITE);}
 P(cap(p,v(0,.74f,.688f),v(0,.81f,.688f),.012f,.010f),DARK);P(cap(p,v(0,.74f,.688f),v(.055f,.74f,.688f),.012f,.010f),DARK);
 for(int i=-1;i<=1;i+=2){for(int j=-1;j<=1;j+=2)P(cap(p,v(.11f*i,1.05f,-.15f+.11f*j),v(.11f*i,1.40f,-.15f+.11f*j),.028f,.028f),WOOD);}
 P(box(p,v(0,1.07f,-.15f),v(.17f,.05f,.17f),.01f),STONE);P(cone(p,v(0,1.40f,-.15f),.23f,.02f,.26f),R);P(len(sub(p,v(0,1.68f,-.15f)))-.04f,AMB);
 P(sm(cone(p,v(0,1.17f,-.15f),.10f,.045f,.13f),len(sub(p,v(0,1.29f,-.15f)))-.05f,.03f),v(.98f,.72f,.18f));P(len(sub(p,v(0,1.15f,-.15f)))-.025f,DARK);
 for(int i=0;i<4;i++){float x=(float[]){-.70f,-.42f,.42f,.70f}[i];P(box(p,v(x,.42f,.345f),v(.105f,.13f,.02f),.02f),WHITE);put(h,box(p,v(x,.42f,.358f),v(.08f,.105f,.02f),.01f),GLOW,0,.75f);}
 put(h,box(p,v(.915f,.42f,-.15f),v(.02f,.12f,.10f),.01f),GLOW,0,.75f);
 // blackboard on an easel, a pile of books
 {V q=rx(ry(sub(p,v(.70f,.30f,.84f)),-.25f),-.15f);for(int i=-1;i<=1;i+=2)P(cap(q,v(.17f*i,.16f,-.02f),v(.21f*i,-.32f,.03f),.018f,.018f),WOOD);P(box(q,v(0,.06f,0),v(.24f,.17f,.018f),.01f),WOOD);P(box(q,v(0,.06f,.012f),v(.21f,.14f,.012f),.005f),v(.10f,.30f,.25f));for(int i=0;i<3;i++)P(cap(q,v(-.13f,.12f-.06f*i,.026f),v(.12f-.09f*(i==2),.12f-.06f*i,.026f),.008f,.008f),WHITE);}
 for(int i=0;i<3;i++)P(box(ry(sub(p,v(-.62f,.04f+.065f*i,.80f)),.3f*i-.2f),v(0,0,0),v(.15f,.030f,.11f),.01f),i==0?RED:i==1?TEAL:AMB);
 bush(p,h,-1.05f,.30f,.12f);bush(p,h,-.34f,.88f,.09f);bush(p,h,1.05f,.12f,.12f);}
// a round observatory with a copper dome, a telescope and bubbling flasks
static void flask(V p,H*h,V c,float s,V k){V q=mul(sub(p,c),1/s);put(h,sm(len(sub(q,v(0,.16f,0)))-.15f,cyl(q,v(0,.34f,0),.045f,.10f,.01f),.05f)*s,q.y<.20f?k:v(.86f,.94f,.95f),.7f,.25f);P(tor(q,v(0,.44f,0),.05f,.014f)*s,WHITE);}
static void lab(V p,H*h){base(p,h);V W=v(.93f,.90f,.84f),D=v(.24f,.62f,.55f);
 P(cyl(p,v(-.12f,.06f,-.12f),.80f,.06f,.02f),STONE);
 {V q=sub(p,v(-.12f,.46f,-.12f));P(cyl(q,v(0,0,0),.66f,.40f,.02f),mul(W,.97f+.04f*(sinf(p.y*46)>.6f)));P(tor(q,v(0,.40f,0),.67f,.045f),AMB);
  V r=ry(sub(p,v(-.12f,.86f,-.12f)),.35f);float dome=mx(len(r)-.64f,-r.y);float a=atan2f(r.x,r.z);P(mx(dome,-box(r,v(0,.45f,.45f),v(.11f,.42f,.50f),.01f)),fabsf(sinf(a*6))<.10f?mul(D,.78f):D);put(h,mx(len(r)-.56f,-r.y),v(.16f,.20f,.34f),.2f,.2f);
  P(cap(r,v(0,.30f,.20f),v(0,.62f,.82f),.085f,.115f),v(.90f,.62f,.20f));P(cap(r,v(0,.60f,.78f),v(0,.67f,.92f),.13f,.13f),v(.62f,.36f,.12f));}
 // wing with a porch
 P(box(p,v(.62f,.30f,.05f),v(.36f,.25f,.38f),.02f),mul(W,1.02f));{V q=ry(sub(p,v(.62f,.54f,.05f)),1.5708f);P(roof(q,v(0,0,0),.46f,.46f,.28f)-.01f,D);}
 P(box(p,v(.62f,.24f,.44f),v(.12f,.20f,.03f),.02f),DARK);P(len(sub(p,v(.69f,.24f,.48f)))-.018f,AMB);
 for(int i=0;i<3;i++){float a=.05f+.62f*i-.62f;V q=ry(sub(p,v(-.12f,.46f,-.12f)),a);P(cyl(rx(sub(q,v(0,0,.65f)),1.5708f),v(0,0,0),.15f,.03f,.01f),WOOD);put(h,cyl(rx(sub(q,v(0,0,.67f)),1.5708f),v(0,0,0),.115f,.03f,.01f),GLOW,0,.75f);}
 // a bench with flasks
 P(box(p,v(-.30f,.20f,.84f),v(.34f,.025f,.13f),.01f),mul(WOOD,1.3f));for(int i=-1;i<=1;i+=2)P(box(p,v(-.30f+.28f*i,.09f,.84f),v(.03f,.10f,.10f),.01f),WOOD);
 flask(p,h,v(-.50f,.22f,.84f),.62f,RED);flask(p,h,v(-.28f,.22f,.86f),.75f,TEAL);flask(p,h,v(-.08f,.22f,.84f),.55f,AMB);
 bush(p,h,-1.02f,.34f,.12f);bush(p,h,.20f,.92f,.09f);bush(p,h,1.06f,.30f,.12f);}
