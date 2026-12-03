const fs = require('node:fs');
const vm = require('node:vm');
const assert = require('node:assert/strict');
const path = require('node:path');
const globals = new Map();
const maps = new Map();
const containers = new Map();
const objects = new Map();
const opened = new Set([1, 2]);
let chest = 2;
let nativeCalls = [];
let cases = 0;
const check = (v, m) => { assert.ok(v, m); cases++; };
const equal = (a,b,m) => { assert.equal(a,b,m); cases++; };
const hooks={};
const context = {
  noone:-4, ds_type_map:1, E_ITEM_DATA:{favorite:'favorite',type:'type',affix:'affix',data:'data'},
  variable_global_exists:k=>globals.has(k), variable_global_get:k=>globals.get(k), variable_global_set:(k,v)=>globals.set(k,v),
  variable_instance_exists:(o,k)=>o && Object.hasOwn(o,k), variable_instance_get:(o,k)=>o[k],
  instance_exists:o=>typeof o==='object' ? [...objects.values()].includes(o) : objects.has(o),
  instance_find:o=>objects.get(o)??-4,
  is_undefined:v=>v===undefined, is_numeric:v=>typeof v==='number', is_array:Array.isArray, is_struct:v=>v!==null&&typeof v==='object'&&!Array.isArray(v),
  ds_exists:v=>maps.has(v)||containers.has(v), ds_map_exists:(v,k)=>maps.get(v)?.has(k)??false, ds_map_find_value:(v,k)=>maps.get(v)?.get(k),
  array_length:a=>a.length, array_push:(a,v)=>a.push(v), array_delete:(a,i,n)=>a.splice(i,n), string:String, string_length:s=>s.length, string_copy:(s,i,n)=>s.slice(i-1,i-1+n), chr:String.fromCharCode, abs:Math.abs, floor:Math.floor, json_stringify:JSON.stringify,
  static_get:o=>Object.getPrototypeOf(o),
  variable_struct_exists:(o,k)=>Object.hasOwn(o,k), variable_struct_get:(o,k)=>o[k], variable_struct_set:(o,k,v)=>o[k]=v,
  Container:{Exists:c=>containers.has(c),GetItem:(c,i,j)=>containers.get(c)?.[j]?.[i]},
  Item:{GetProperty:(v,k)=>maps.get(v)?.get(k)},
  ModInstance:{Find:()=>-4,Exists:()=>false}, asset_get_index:()=>-1, is_callable:f=>typeof f==='function', is_method:f=>typeof f==='function', method_call:(f,args)=>f(...args), script_execute_ext:(f,args)=>f(...args), device_mouse_x_to_gui:()=>500,device_mouse_y_to_gui:()=>500,display_get_gui_width:()=>1920,display_get_gui_height:()=>1080, min:Math.min,max:Math.max, mouse_check_button:()=>false,mb_left:0,mb_right:1,
  OnModLoad:f=>hooks.load=f,OnWorldGenerationEnd:f=>hooks.world=f,OnModUpdate:f=>hooks.update=f,OnModDrawEnd:f=>hooks.drawEnd=f
};
const src=(fs.readFileSync(path.join(__dirname,'../src/scan_catalog.gml'),'utf8')+"\n"+fs.readFileSync(path.join(__dirname,'../src/runtime_scan.gml'),'utf8')+"\n"+fs.readFileSync(path.join(__dirname,'../src/diagnostics.gml'),'utf8')+"\n"+fs.readFileSync(path.join(__dirname,'../src/compat.gml'),'utf8')+"\n"+fs.readFileSync(path.join(__dirname,'../src/geometry.gml'),'utf8')+"\n"+fs.readFileSync(path.join(__dirname,'../src/main.gml'),'utf8')).replace(/([_a-zA-Z][_a-zA-Z0-9]*)\[\?\s*(\d+)\]/g,'ds_map_find_value($1,$2)');
vm.createContext(context);vm.runInContext(src.replace(/\bmod\b/g, '%'),context);
const s=context.MT_State(); s.scan.passive=false;
Object.assign(s,{openFn:c=>opened.has(c), chestFn:()=>chest, widthFn:c=>containers.get(c)[0].length,heightFn:c=>containers.get(c).length,bankObject:10,storageObject:11,npcObject:12,modalObjects:[12,13],coinFn:id=>[173,174,175,807].includes(id),forbiddenIdsFn:c=>c===4?[9]:[],forbiddenTypesFn:c=>c===4?['Quest']:[],moveFn:(m,d)=>{nativeCalls.push(['move',m,d]);for(const rows of containers.values())for(const row of rows){let i=row.indexOf(m);if(i!==-1)row[i]=undefined;}containers.get(d)[0].push(m);},equipFn:m=>{nativeCalls.push(['equip',m]);if(maps.get(m).get('type')!=='Head')return;for(const row of containers.get(1)){let i=row.indexOf(m);if(i!==-1)row[i]=undefined;}containers.get(5)[0].push(m);}});
for(let c=1;c<=5;c++)containers.set(c,[[undefined,undefined,undefined,undefined,undefined,undefined]]);
globals.set('__INVENTORY',1);globals.set('__CONTAINER_BANK__',3);globals.set('__EQUIPMENT',{head:0,body:1});globals.set('__PLAYER_INFO',{container:5});
function item(m,id,type='Etc',qty=1,favorite=false){maps.set(m,new Map([[0,id],[6,999],[s.quantityKey,qty],['type',type],['favorite',favorite]]));return m;}
function put(c,m,i=0){containers.get(c)[0][i]=m;return {c,i,j:0,item:m};}
function drag(slot){context.MT_Reset(s);context.MT_Visit(s,slot);}
check(context.MT_Pair(s),'chest pair');equal(s.route,'chest');
let a=put(2,item(101,2,'Etc',999));drag(a);equal(nativeCalls.at(-1)[2],1);equal(s.moves,1);context.MT_Visit(s,a);equal(nativeCalls.length,1);
let b=put(1,item(102,3,'Etc',99));drag(b);equal(nativeCalls.at(-1)[2],2);equal(s.moves,2);
let f=put(1,item(103,4,'Etc',1,true));drag(f);equal(nativeCalls.length,2);
let stale=put(1,item(104,5));put(1,item(105,6));drag(stale);equal(nativeCalls.length,2);
objects.set(10,{});objects.set(12,{});check(context.MT_Pair(s),'bank pair');equal(s.route,'bank');check(!context.MT_Modal(s));
let coin=put(1,item(106,173,'Currency',50));drag(coin);equal(nativeCalls.at(-1)[2],3);equal(s.moves,3);
let wood=put(1,item(107,2));drag(wood);equal(nativeCalls.length,3);equal(s.rejected,1);
let bankcoin=put(3,item(108,174,'Currency',3));drag(bankcoin);equal(nativeCalls.at(-1)[2],1);equal(s.moves,4);
let closing=put(3,item(109,175,'Currency',2));objects.delete(10);drag(closing);equal(nativeCalls.length,4);
objects.set(11,{container:4});check(context.MT_Pair(s));equal(s.route,'storage');
let banned=put(1,item(110,9));drag(banned);equal(nativeCalls.length,4);let quest=put(1,item(111,11,'Quest'));drag(quest);equal(nativeCalls.length,4);
let allowed=put(1,item(112,12));drag(allowed);equal(nativeCalls.at(-1)[2],4);
let storage=put(4,item(113,13));drag(storage);equal(nativeCalls.at(-1)[2],1);
objects.delete(11);objects.delete(12);chest=undefined;check(context.MT_Pair(s));equal(s.route,'inventory');
containers.get(1).push(Array(6).fill(undefined));
s.positionFn=(m,d,i,j)=>{nativeCalls.push(['position',m,d,i,j]);for(const rows of containers.values())for(const row of rows){let k=row.indexOf(m);if(k!==-1)row[k]=undefined;}containers.get(d)[j][i]=m;};
let helmet=put(1,item(114,15,'Head'));drag(helmet);equal(nativeCalls.at(-1)[0],'position');equal(nativeCalls.at(-1)[4],1);equal(s.moves,7);
let equipped=put(5,item(115,16,'Head'));drag(equipped);equal(nativeCalls.at(-1)[2],1);equal(s.moves,8);
let material=put(1,item(116,17));drag(material);equal(nativeCalls.at(-1)[0],'position');equal(nativeCalls.at(-1)[4],1);equal(s.moves,9);
objects.set(13,{});check(context.MT_Modal(s));objects.delete(13);
chest=2;check(context.MT_Pair(s));equal(s.route,'chest');
let duplicate=put(1,item(117,18));put(2,duplicate.item);equal(context.MT_Slot(s,duplicate.item),undefined);put(2,undefined);equal(context.MT_Slot(s,duplicate.item).c,1);

objects.delete(12); chest=undefined;
containers.set(6, [[undefined,undefined,undefined,undefined,undefined,undefined]]);
s.backpackObject=14;
s.interactableFn=c=>c!==7;
s.forbiddenIdsFn=c=>c===6?[66]:[];
s.forbiddenTypesFn=c=>c===6?['Backpack']:[];
const bag=item(120,50,'Backpack');
objects.set(14,{container:6,itemMap:bag});
check(context.MT_Pair(s),'backpack pair');equal(s.route,'backpack');equal(s.chest,6);equal(s.backpackItem,bag);
const beforeBag=nativeCalls.length;
drag(put(1,bag));equal(nativeCalls.length,beforeBag,'do not move opened bag');
drag(put(1,item(121,51,'Backpack')));equal(nativeCalls.length,beforeBag,'no nested bags');
drag(put(1,item(122,66,'Etc')));equal(nativeCalls.length,beforeBag,'forbidden item id');
drag(put(1,item(123,67,'Etc')));equal(nativeCalls.at(-1)[2],6,'deposit into backpack');
drag(put(6,item(124,68,'Etc')));equal(nativeCalls.at(-1)[2],1,'withdraw from backpack');
s.forbiddenTypesFn=c=>undefined;
drag(put(1,item(125,69)));equal(nativeCalls.length,beforeBag+2,'unknown backpack restrictions refuse deposit');
s.forbiddenTypesFn=c=>c===6?['Backpack']:[];
objects.set(10,{});check(!context.MT_Pair(s),'ambiguous target');objects.delete(10);
objects.get(14).itemMap=item(126,52,'Backpack');
check(!context.MT_Available(s,6),'replaced backing item invalidates route');
check(context.MT_Pair(s));equal(s.backpackItem,126);
objects.delete(14);check(context.MT_Pair(s));equal(s.route,'inventory');
chest=2;check(context.MT_Pair(s));equal(s.route,'chest');
s.forbiddenTypesFn=c=>c===2?['Quest']:[]; const beforeChest=nativeCalls.length;
drag(put(1,item(127,70,'Quest')));equal(nativeCalls.length,beforeChest,'restricted chest');
s.forbiddenTypesFn=c=>[];
let visible=put(2,item(128,71));globals.set('__CONTAINER_SURFACE_ITEM_QUEUE',{itemMap:visible.item,itemID:71});
s.lastQueue=undefined;equal(context.MT_FreshSlot(s).c,2);equal(context.MT_FreshSlot(s),undefined,'no stale tooltip reuse');
globals.set('__CONTAINER_SURFACE_ITEM_QUEUE',{itemMap:visible.item,itemID:72});equal(context.MT_FreshSlot(s),undefined,'mismatched tooltip');
globals.delete('__CONTAINER_SURFACE_ITEM_QUEUE');equal(context.MT_FreshSlot(s),undefined,'missing queue');
const testMove=s.moveFn;const testPosition=s.positionFn;
const nativeNames=['container_item_move','container_item_move_position','container_item_pickup','container_item_drop_one','chest_get_open','container_get_open','container_get_global_picked_item','net_is_connected','container_get_grid_width','container_get_grid_height','container_quick_equip','item_is_coin','container_get_forbidden_item_ids','container_get_forbidden_item_types','container_get_interactable'];
const assets=new Map(nativeNames.map((x,i)=>[x,i+100]));
assets.set('objGUIBank',10);assets.set('objGUINPCStorageController',11);assets.set('objGUINPCController',12);assets.set('objGUI',20);assets.set('objGUIMenuController',13);
context.asset_get_index=k=>assets.get(k)??-1;context.method=(_self,_index)=>()=>true;
s.stopped=false;context.MT_Setup(s);check(!s.ready,'unsupported old interface rejected');check(s.stopped);check(s.status.includes('Seas of Fortune'));s.stopped=false;
assets.set('gui_chest_view_full',200);assets.set('objGUIBackpack',14);assets.set('objGUIEndlessContainer',15);assets.set('objGUIFuelRecyclerController',16);assets.set('objGUIMirror',17);
context.MT_Setup(s);check(s.ready);check(!s.stopped);equal(s.quantityKey,125);equal(s.backpackObject,14);check(s.modalObjects.includes(15));check(s.modalObjects.includes(16));check(s.modalObjects.includes(17));
objects.set(15,{});check(context.MT_Modal(s),'endless store is not an ordinary chest');objects.delete(15);
assets.delete('container_get_forbidden_item_types');context.MT_Setup(s);check(s.stopped,'missing restrictions fail closed');
s.stopped=false;
s.moveFn=testMove;s.positionFn=testPosition;s.pickedFn=()=>undefined;
s.openFn=c=>opened.has(c);s.chestFn=()=>chest;s.widthFn=c=>containers.get(c)[0].length;s.heightFn=c=>containers.get(c).length;s.forbiddenIdsFn=()=>[];s.forbiddenTypesFn=()=>[];
check(context.MT_Pair(s),'restore chest pair');
context.MT_Reset(s);s.pending=true;s.pressFrame=10;s.frame=10;s.pressX=10;s.pressY=10;
let first=put(1,item(130,100),0);
context.MT_Observe(s,first,10,10);check(s.active,'single gesture starts');equal(s.queuedSlot,undefined,'native first click not repeated');
context.MT_Observe(s,first,11,10);equal(s.queuedSlot,undefined,'same slot not processed twice');
let second=put(1,item(131,101),1);
s.frame++;
context.MT_Observe(s,second,20,10);equal(s.queuedSlot.item,131,'next inventory slot queued');context.MT_Visit(s,s.queuedSlot);s.queuedSlot=undefined;equal(nativeCalls.at(-1)[2],2,'inventory to chest');
let third=put(2,item(132,102),0);
s.frame++;
context.MT_Observe(s,third,20,50);equal(s.queuedSlot.item,132,'same held gesture crosses to chest');context.MT_Visit(s,s.queuedSlot);s.queuedSlot=undefined;equal(nativeCalls.at(-1)[2],1,'chest to inventory');
let fourth=put(1,item(133,103),1);
s.frame++;
context.MT_Observe(s,fourth,20,10);equal(s.queuedSlot.item,133,'previously visited inventory slot can be used again');context.MT_Visit(s,s.queuedSlot);s.queuedSlot=undefined;equal(nativeCalls.at(-1)[2],2,'return to inventory transfers to chest');
context.MT_Observe(s,undefined,20,10);let replacement=put(1,item(134,104),1);context.MT_Observe(s,replacement,20,10);equal(s.queuedSlot,undefined,'no ping-pong when stationary slot refills');
context.MT_Observe(s,undefined,200,200);context.MT_Observe(s,replacement,20,10);equal(s.queuedSlot.item,134,'re-entry after moving away');
context.MT_Reset(s);check(!s.active);equal(s.queuedSlot,undefined);equal(s.lastSlot,'');
context.MT_Observe(s,replacement,20,10);equal(s.queuedSlot,undefined,'released gesture does not move');
s.pending=true;s.pressX=10;s.pressY=10;s.pressFrame=20;s.frame=21;context.MT_Observe(s,replacement,20,10);equal(s.queuedSlot.item,134,'first observed slot after leaving original click can move');
context.MT_Reset(s);s.pending=true;s.pressX=10;s.pressY=10;s.pressFrame=22;s.frame=22;context.MT_Observe(s,replacement,20,10);equal(s.queuedSlot,undefined,'same-frame first click never repeated');


// A clean in-memory container fixture for the added mechanics.
let held;
let seq=1000;
const make=(id,n=1,extra={})=>{let m=item(seq++,id,'Etc',n);for(const [k,v] of Object.entries(extra))maps.get(m).set(k,v);return m;};
const set=(c,i,j,m)=>{containers.get(c)[j][i]=m;return {c,i,j,item:m};};
const q=m=>context.MT_Quantity(m);
const at=(c,i,j)=>containers.get(c)[j][i];
const total=id=>[...containers.values()].flat(2).concat([held]).filter(m=>maps.get(m)?.get(0)===id).reduce((a,m)=>a+q(m),0);
const reset=(target=undefined)=>{s.preFrame=-1;held=undefined;chest=target;for(let c of [1,2,5])containers.set(c,Array.from({length:c===1?3:2},()=>Array(4).fill(undefined)));context.MT_Reset(s);check(context.MT_Pair(s));};
s.pickedFn=()=>held;
s.dbFn=()=>999;
s.pickupFn=(i,j,c)=>{
  let current=at(c,i,j);
  if(held===undefined){held=current;set(c,i,j,undefined);return;}
  if(current===undefined){set(c,i,j,held);held=undefined;return;}
  if(context.MT_SameStack(current,held)&&q(current)+q(held)<=999){maps.get(current).set(s.quantityKey,q(current)+q(held));held=undefined;return;}
  let old=held;held=current;set(c,i,j,old);
};
s.dropFn=(i,j,c)=>{if(held===undefined)return;let cur=at(c,i,j);if(cur===undefined){cur=make(maps.get(held).get(0),0);set(c,i,j,cur);}if(maps.get(cur).get(0)!==maps.get(held).get(0)||q(cur)>=999)return;maps.get(cur).set(s.quantityKey,q(cur)+1);maps.get(held).set(s.quantityKey,q(held)-1);if(q(held)===0)held=undefined;};
reset();let hot=set(1,0,0,make(201,12));drag(hot);equal(at(1,0,0),undefined,'hotbar source emptied');equal(q(at(1,0,1)),12,'hotbar to main');equal(total(201),12,'conservation hotbar');
let main={c:1,i:0,j:1,item:at(1,0,1)};drag(main);equal(q(at(1,0,0)),12,'main to hotbar');equal(at(1,0,1),undefined);
reset();let merge=set(1,2,0,make(201,5));set(1,2,1,make(201,8));drag(merge);equal(q(at(1,2,1)),13,'merge in opposite partition');equal(at(1,2,0),undefined);equal(total(201),13);
reset();for(let j=1;j<3;j++)for(let i=0;i<4;i++)set(1,i,j,make(500+i+j*4));let blocked=set(1,0,0,make(201,5));drag(blocked);equal(at(1,0,0),blocked.item,'full target does not move within hotbar');equal(at(1,1,0),undefined);
reset();let fav=set(1,0,0,make(201,5,{favorite:true}));drag(fav);equal(at(1,0,0),fav.item,'favorite protected');
reset();let filtered=set(1,0,0,make(201,5));let wrong=set(1,1,0,make(202,5));held=make(201,3);s.filter=held;context.MT_Visit(s,wrong);equal(at(1,1,0),wrong.item);context.MT_Visit(s,filtered);equal(at(1,0,0),undefined);equal(q(held),3,'matching shift preserves carried stack');equal(total(201),8);
reset();held=make(201,10);let collect=set(1,0,1,make(201,7));context.MT_Collect(s,collect);equal(q(held),17,'collect same stacks');equal(at(1,0,1),undefined);equal(total(201),17);
let different=set(1,1,1,make(202,2));context.MT_Collect(s,different);equal(q(held),17);equal(q(at(1,1,1)),2);
let over=set(1,2,1,make(201,990));context.MT_Collect(s,over);equal(q(held),17);equal(q(at(1,2,1)),990);
let affixed=set(1,3,1,make(201,2,{affix:4}));context.MT_Collect(s,affixed);equal(q(held),17);equal(q(at(1,3,1)),2);
reset();held=make(201,10);let drop=set(1,0,1,make(201,2));check(context.MT_DropOne(s,drop));equal(q(held),9);equal(q(at(1,0,1)),3);check(context.MT_DropOne(s,drop));equal(q(at(1,0,1)),4);check(context.MT_DropOne(s,{c:1,i:1,j:1,item:undefined}));equal(q(at(1,1,1)),1);equal(total(201),12,'RMB conservation');
reset(2);let wheel=set(2,0,0,make(201,5));set(1,0,0,make(201,3));context.MT_Wheel(s,wheel,-1);equal(q(at(2,0,0)),4);equal(q(at(1,0,0)),4);equal(held,undefined);equal(total(201),8,'wheel push conservation');context.MT_Wheel(s,{c:2,i:0,j:0,item:at(2,0,0)},1);equal(q(at(2,0,0)),5);equal(q(at(1,0,0)),3);equal(held,undefined);equal(total(201),8,'wheel pull conservation');
reset();let recover=set(1,0,0,make(201,8));s.mode=1;s.pending=true;s.snapshot=context.MT_Snapshot(s);held=recover.item;set(1,0,0,undefined);check(context.MT_RecoverFirst(s),'native vanilla first pickup recovered');equal(held,undefined);equal(q(at(1,0,0)),8);check(s.firstSlot);context.MT_Visit(s,s.firstSlot);equal(q(at(1,0,1)),8);equal(total(201),8);
reset();let hover=set(1,0,0,make(201,1));let mode=3;s.mode=mode;s.verifiedHover=[];let hoverCalls=0;s.hoverContainerFn=()=>{hoverCalls++;throw Error('unsafe self');};s.hoverIFn=s.hoverJFn=s.inContainerFn=s.hoverContainerFn;globals.set('__CONTAINER_SURFACE_ITEM_QUEUE',{itemMap:hover.item,itemID:201});s.lastQueue=undefined;equal(context.MT_ResolveSlot(s).i,0);globals.delete('__CONTAINER_SURFACE_ITEM_QUEUE');equal(context.MT_ResolveSlot(s),undefined,'unverified empty slot is rejected');equal(hoverCalls,0,'unverified native hover API never invoked');
reset();let initial=set(1,0,0,make(201,5));s.status='Inventory open';s.mode=1;s.ready=true;s.frame=22;s.pressFrame=22;s.x=25;s.y=30;s.hover={slot:initial,frame:21,x:25,y:30};context.window_has_focus=()=>true;context.mouse_check_button=()=>true;context.vk_alt=18;context.vk_control=17;context.keyboard_check=k=>k===16;context.mb_left=0;context.vk_shift=16;context.device_mouse_x_to_gui=()=>25;context.device_mouse_y_to_gui=()=>30;globals.set('__K_MENU_LEFT_CLICK_PRESSED',true);context.MT_PreDraw();equal(globals.get('__K_MENU_LEFT_CLICK_PRESSED'),false,'confirmed shift click captured');check(s.captured);equal(s.captureKey,context.MT_SlotKey(initial));
reset();let part=set(1,0,0,make(201,10));set(1,0,1,make(201,995));s.pickupFn=(i,j,c)=>{let cur=at(c,i,j);if(held===undefined){held=cur;set(c,i,j,undefined);return;}if(cur===undefined){set(c,i,j,held);held=undefined;return;}if(context.MT_SameStack(cur,held)){let n=Math.min(999-q(cur),q(held));maps.get(cur).set(s.quantityKey,q(cur)+n);maps.get(held).set(s.quantityKey,q(held)-n);if(!q(held))held=undefined;}};drag(part);equal(q(at(1,0,1)),999,'partial merge');equal(q(at(1,1,1)),6,'remainder goes to opposite partition');equal(total(201),1005);equal(held,undefined);check(!s.stopped);
reset(2);
let quantityTest=set(1,0,0,make(201,4));
equal(context.MT_Quantity(quantityTest.item),4,'quantity != stack capacity');
equal(context.MT_Capacity(s,quantityTest.item),999,'maximum size != quantity');
{
  reset(2);
  let slot=set(2,0,0,make(201,8));set(1,0,0,make(201,2));
  context.MT_RunWheel(s,slot,-1);equal(q(at(2,0,0)),7,'push correct real quantity');equal(q(at(1,0,0)),3);equal(total(201),10);
  context.MT_RunWheel(s,{c:2,i:0,j:0,item:at(2,0,0)},1);equal(q(at(2,0,0)),8);equal(q(at(1,0,0)),2);equal(total(201),10);equal(held,undefined);
  let savedDrop=s.dropFn;
  s.dropFn=()=>{throw new Error('test drop failure');};
  let before=s.failures[4];context.MT_RunWheel(s,slot,-1);equal(s.failures[4],before+1,'wheel error is scoped');check(!s.stopped,'wheel error cannot stop mod');equal(held,undefined,'remainder restored');equal(total(201),10);
  s.dropFn=savedDrop;
  let move=set(1,1,1,make(250,6));s.mode=1;context.MT_Execute(s,move);check(!s.stopped);equal(at(1,1,1),undefined,'shift still works after wheel failure');
  reset();held=make(201,6);let dest=set(1,1,0,make(201,4));s.mode=3;context.MT_Execute(s,dest);equal(q(held),5);equal(q(at(1,1,0)),5);equal(total(201),10);
  s.mode=2;context.MT_Execute(s,{c:1,i:1,j:0,item:at(1,1,0)});equal(q(held),10);equal(at(1,1,0),undefined);equal(total(201),10);
}
let wrongSchema=make(201,4);maps.get(wrongSchema).delete(125);maps.get(wrongSchema).set(114,4);
check(!context.MT_ItemValid(wrongSchema),'wrong profile quantity key is rejected');
equal(context.MT_Quantity(wrongSchema),0,'old schema must not be used');
reset(2);
s.report=[];s.traceCount=0;s.discarded=0;s.reasons={};s.reasonNames=[];
set(1,0,0,make(201,37));set(2,1,0,make(202,11));
held=make(203,9);
for(let i=0;i<605;i++) context.MT_Log(s,`trace ${i}`);
equal(s.report.length,600,'bounded trace');equal(s.discarded,5,'dropped line count');check(s.report[0].includes('trace 5'));
context.MT_Reason(s,'test-rejection');context.MT_Reason(s,'test-rejection');equal(s.reasons['test-rejection'],2);
let clipboard='';context.clipboard_set_text=v=>{clipboard=v;};s.initPhase='ready';context.MT_Report(s);
check(clipboard.includes('Mouse Tweaks 1.0.10'));check(clipboard.includes('test-rejection=2'));
check(clipboard.includes('Cursor map=') && clipboard.includes('qty=9 cap=999'));
check(clipboard.includes('id=201 qty=37 cap=999'));check(clipboard.includes('id=202 qty=11 cap=999'));
check(clipboard.includes('--- Trace ---'));check(clipboard.includes('discarded='));
let beforeFault=s.sessionFaults;s.mode=0;s.operation=0;context.MT_EventFault(s,'test','synthetic');equal(s.sessionFaults,beforeFault+1);check(!s.stopped,'idle diagnostic fault does not disable mod');
console.log(`${cases} assertions passed`);
reset(2);held=undefined;
check(context.MT_Equipment()===5,'actual player equipment container, not equipment enum');
check(context.MT_Containers(s).includes(5),'equipment remains tracked while chest open');
let armor=set(5,0,0,make(201,1));equal(context.MT_Slot(s,armor.item).c,5);drag(armor);equal(at(5,0,0),undefined,'unequip with chest open');equal(nativeCalls.at(-1)[2],1,'unequip targets personal inventory not chest');
reset();armor=set(5,1,0,make(202,1));context.MT_RunWheel(s,armor,-1);equal(at(5,1,0),undefined,'wheel down removes non-stackable equipment');equal(nativeCalls.at(-1)[2],1);
reset();let locked=set(1,0,0,make(201,7,{favorite:true}));let target=set(1,0,1,make(201,3));
check(context.MT_Favorite(locked.item));context.MT_Visit(s,locked);equal(q(at(1,0,0)),7);context.MT_RunWheel(s,locked,-1);equal(q(at(1,0,0)),7);
held=make(201,4);context.MT_Collect(s,locked);equal(q(held),4);equal(q(at(1,0,0)),7);check(!context.MT_DropOne(s,locked));equal(q(held),4);held=undefined;
s.frame=100;globals.set('__K_SELECT_ITEM_LEFT_PRESSED',true);globals.set('__K_SELECT_ITEM_RIGHT_PRESSED',true);globals.set('__K_CONTEXT_ACTION_3',true);
let count=s.wheelCaptured;check(context.MT_ClaimWheel(s,locked),'wheel owned even on favorite');equal(s.wheelCaptured,count+1);equal(globals.get('__K_SELECT_ITEM_LEFT_PRESSED'),false);equal(globals.get('__K_SELECT_ITEM_RIGHT_PRESSED'),false);equal(globals.get('__K_CONTEXT_ACTION_3'),true,'unrelated input untouched');check(context.MT_ClaimWheel(s,locked));equal(s.wheelCaptured,count+1,'same wheel event counted once');
globals.set('__K_SELECT_ITEM_RIGHT_PRESSED',true);check(!context.MT_ClaimWheel(s,{c:1,i:3,j:2,item:undefined}),'empty unidentified slot not captured');equal(globals.get('__K_SELECT_ITEM_RIGHT_PRESSED'),true);
reset();locked=set(1,1,0,make(201,7,{favorite:true}));s.status='Inventory open';s.mode=1;s.ready=true;s.frame=22;s.pressFrame=22;s.x=25;s.y=30;s.hover={slot:locked,frame:21,x:25,y:30};context.keyboard_check=k=>k===16;globals.set('__K_MENU_LEFT_CLICK_PRESSED',true);context.MT_PreDraw();equal(globals.get('__K_MENU_LEFT_CLICK_PRESSED'),false,'favorite shift first click protected');check(s.captured);
s.preFrame=-1;context.keyboard_check=k=>k===16||k===18;globals.set('__K_MENU_LEFT_CLICK_PRESSED',true);context.MT_PreDraw();equal(globals.get('__K_MENU_LEFT_CLICK_PRESSED'),true,'Alt-click stays native');context.keyboard_check=k=>k===16;
reset();s.specialSpecs=[{obj:21,fields:['container','container2']}];s.modalObjects=[21,12];s.interactableFn=c=>c!==8;containers.set(7,[[undefined,undefined]]);containers.set(8,[[undefined,undefined]]);objects.set(21,{container:7,container2:8});check(context.MT_Pair(s));equal(s.route,'special');check(!context.MT_Modal(s));check(context.MT_Available(s,7));check(!context.MT_Available(s,8),'disabled special slot not processed');let station=set(7,0,0,make(202,1));equal(context.MT_Slot(s,station.item).c,7);check(!context.MT_Accepts(s,7,station.item),'never auto-insert into restricted station');drag(station);equal(at(7,0,0),undefined);equal(nativeCalls.at(-1)[2],1);
objects.delete(21);check(!context.MT_Available(s,7),'destroyed controller immediately invalidates special slot');check(context.MT_Pair(s));equal(s.route,'inventory');s.specialSpecs=[];
console.log(`Extended checks: ${cases} assertions passed`);
reset();for(let c of [3,4,6,7,8]) if(containers.has(c)) containers.set(c,[[undefined,undefined,undefined,undefined]]);s.coinFn=id=>[173,174,175,807].includes(id);s.interactableFn=()=>true;
containers.set(5,Array.from({length:3},()=>Array(9).fill(undefined)));
for(let j=0;j<3;j++)for(let i=0;i<9;i++){
  const m=make(800+j*9+i,1,{6:1,type:'Equipment'});
  let slot=set(5,i,j,m);
  let found=context.MT_Slot(s,m);equal(found.c,5,'personal slot container');equal(found.i,i);equal(found.j,j);
  set(5,i,j,undefined);
}
let purse=set(5,8,2,make(173,12,{type:'Currency'}));
let callsBefore=nativeCalls.length;drag(purse);equal(at(5,8,2),undefined,'purse stack removed');equal(nativeCalls.at(-1)[0],'position','coin withdrawal uses exact position');equal(nativeCalls.at(-1)[2],1);check(nativeCalls.at(-1)[4]>0,'purse to main inventory');equal(total(173),12);
reset();s.coinFn=id=>[173,174,175,807].includes(id);containers.set(5,Array.from({length:3},()=>Array(9).fill(undefined)));purse=set(5,8,2,make(173,12,{type:'Currency'}));set(1,0,1,make(173,3,{type:'Currency'}));context.MT_RunWheel(s,purse,-1);equal(q(at(5,8,2)),11);equal(q(at(1,0,1)),4);equal(total(173),15);equal(held,undefined);purse.item=at(5,8,2);context.MT_RunWheel(s,purse,1);equal(q(at(5,8,2)),12);equal(q(at(1,0,1)),3);equal(total(173),15);
held=make(173,5,{type:'Currency'});check(context.MT_DropOne(s,purse));equal(q(at(5,8,2)),13);equal(q(held),4);let emptyPersonal={c:5,i:7,j:2,item:undefined};check(!context.MT_DropOne(s,emptyPersonal),'do not guess type of empty equipment slot');equal(held===undefined,false);equal(q(held),4);held=undefined;
reset(2);let lockDest=set(1,0,1,make(201,3,{favorite:true}));let fromChest=set(2,0,0,make(201,5));drag(fromChest);equal(q(at(1,0,1)),3,'automatic move never merges into a locked stack');equal(at(2,0,0),undefined);equal(total(201),8);equal(nativeCalls.at(-1)[0],'position');
reset();objects.set(10,{});containers.set(3,[[undefined,undefined,undefined,undefined]]);check(context.MT_Pair(s));s.coinFn=id=>id===173||id===174;let bank=set(3,0,0,make(173,12,{type:'Currency'}));set(1,0,0,make(173,3,{type:'Currency'}));context.MT_RunWheel(s,bank,-1);equal(q(at(3,0,0)),11);equal(q(at(1,0,0)),4);equal(total(173),15);bank.item=at(3,0,0);context.MT_RunWheel(s,bank,1);equal(q(at(3,0,0)),12);equal(q(at(1,0,0)),3);equal(total(173),15);held=make(174,1,{type:'Currency'});check(!context.MT_DropOne(s,bank),'no deposit of different denomination into occupied slot');check(!context.MT_DropOne(s,{c:3,i:1,j:0,item:undefined}),'no guessed bank empty slot');held=undefined;objects.delete(10);
console.log(`Full personal grid and protected transfer checks: ${cases} assertions passed`);
reset(2);
const foreign = new Map();
const nativeInstanceExists = context.instance_exists;
context.instance_exists=o=>nativeInstanceExists(o)||[...foreign.values()].includes(o);
context.ModInstance={Find:name=>foreign.get(name)??-4,Exists:obj=>[...foreign.values()].includes(obj)};
let mx=900,my=500,buttons=false;
context.device_mouse_x_to_gui=()=>mx;context.device_mouse_y_to_gui=()=>my;context.mouse_check_button=()=>buttons;
context.display_get_gui_width=()=>1920;context.display_get_gui_height=()=>1080;context.min=Math.min;
context.asset_get_index=name=>name==='objGUIReforgeController'?21:-1;
s.compatOwner='';s.compatHeld=false;
equal(context.MT_CompatOwner(s),'','standalone mode needs no mods');check(context.MT_CompatGate(s));
let standalone=set(2,0,0,make(201,4));s.mode=1;context.MT_Execute(s,standalone);equal(at(2,0,0),undefined,'standalone still transfers');
foreign.set('jei',{open:true,frameCapture:false,shielded:false,captureLeft:false,captureRight:false,searchFocused:false,binding:'',dragTarget:'',configOpen:false,detailOpen:false});
mx=100;equal(context.MT_CompatOwner(s),'JEI','JEI sidebar captured before its own update');mx=900;equal(context.MT_CompatOwner(s),'','JEI sidebar does not disable real inventory');
foreign.get('jei').detailOpen=true;equal(context.MT_CompatOwner(s),'JEI','recipe modal conservative guard');foreign.get('jei').detailOpen=false;
foreign.get('jei').searchFocused=true;equal(context.MT_CompatOwner(s),'JEI','search focus');foreign.get('jei').searchFocused=false;
foreign.get('jei').captureLeft=true;equal(context.MT_CompatOwner(s),'JEI','foreign gesture capture');foreign.get('jei').captureLeft=false;
let protectedSlot=set(2,0,1,make(201,6));s.mode=1;mx=100;buttons=true;s.queuedSlot=protectedSlot;s.wheelSlot=protectedSlot;
let prev=s.compatDelegations;check(!context.MT_CompatGate(s));equal(s.queuedSlot,undefined);equal(s.wheelSlot,undefined);equal(s.compatDelegations,prev+1);equal(s.mode,0);
mx=900;check(!context.MT_CompatGate(s),'gesture begun in JEI cannot escape to inventory while held');buttons=false;check(context.MT_CompatGate(s),'release restores inventory control');
mx=100;s.mode=1;let qty=q(at(2,0,1));context.MT_Execute(s,protectedSlot);equal(q(at(2,0,1)),qty,'late ownership check blocks queued transfer');
mx=900;foreign.get('jei').open=false;check(context.MT_CompatGate(s));
foreign.set('BO',{busy:true,button_ready:true,open_chest_container:2,hovered_filter_index:-1,feedback_active:false});equal(context.MT_CompatOwner(s),'Better Organizer');
foreign.get('BO').busy=false;globals.set('BO_ButtonGeometry',()=>({x:900,y:500,hit_size:40}));equal(context.MT_CompatOwner(s),'Better Organizer','button rectangle');mx=950;equal(context.MT_CompatOwner(s),'');globals.set('BO_HoveredFilterIndex',()=>3);equal(context.MT_CompatOwner(s),'Better Organizer','filter button');globals.delete('BO_HoveredFilterIndex');foreign.get('BO').hovered_filter_index=2;equal(context.MT_CompatOwner(s),'Better Organizer','filter field fallback');foreign.delete('BO');globals.delete('BO_ButtonGeometry');
globals.set('__cn_native_view',{slot_ready:true,failed:false,anchor:{container:2}});equal(context.MT_CompatOwner(s),'Chest Network','active network owns chest');globals.get('__cn_native_view').anchor=undefined;equal(context.MT_CompatOwner(s),'Chest Network','first open frame guarded');globals.get('__cn_native_view').failed=true;equal(context.MT_CompatOwner(s),'','unsupported game build leaves standard chest available');globals.get('__cn_native_view').failed=false;chest=undefined;check(context.MT_Pair(s));equal(context.MT_CompatOwner(s),'','network absent from personal inventory');globals.delete('__cn_native_view');
foreign.set('SiRansQoL.TargetReforge',{running:true,dragging:false,shielded:false,panel:[800,400,1100,600]});objects.set(21,{});equal(context.MT_CompatOwner(s),'Target Reforge');foreign.get('SiRansQoL.TargetReforge').running=false;mx=900;equal(context.MT_CompatOwner(s),'Target Reforge','reforge UI hit');mx=1200;equal(context.MT_CompatOwner(s),'');objects.delete(21);equal(context.MT_CompatOwner(s),'','stale reforge state ignored');foreign.delete('SiRansQoL.TargetReforge');
foreign.get('jei').open=true;mx=100;foreign.set('ModList',{mlFiles:['jei.zip','MouseTweaks.zip'],mlOn:[false,true]});globals.set('__ML_SCAN__',{'jei.zip':{ok:true,skeys:['JEI@cs_jei_on_mod_update']},'MouseTweaks.zip':{ok:true,skeys:['MouseTweaks@main']}});equal(context.MT_CompatOwner(s),'','disabled JEI stale state ignored');foreign.get('ModList').mlOn[0]=true;equal(context.MT_CompatOwner(s),'JEI');foreign.get('ModList').mlOn[1]=false;equal(context.MT_CompatOwner(s),'ModList','disabled Mouse Tweaks never claims input');foreign.delete('ModList');globals.delete('__ML_SCAN__');foreign.delete('jei');
let registered=[];let ini={};let openFile='';context.ini_open=name=>{openFile=name;};context.ini_write_real=(section,key,value)=>{ini[openFile+':'+section+':'+key]=value;};context.ini_close=()=>{openFile='';};
context.MT_CompatSettings(s);equal(registered.length,0);globals.set('__SIRAN_MOD_SETTINGS',{version:2,register:p=>registered.push(p)});context.MT_CompatSettings(s);equal(registered.length,0,'unknown API version ignored');
const api={version:1,register:p=>{registered.push(p);return true;}};globals.set('__SIRAN_MOD_SETTINGS',api);context.MT_CompatSettings(s);context.MT_CompatSettings(s);equal(registered.length,1,'register only once');equal(registered[0].id,'mousetweaks.settings');equal(registered[0].options.length,8);check(s.compatSettings);for(const option of registered[0].options){equal(option.name.length,3);equal(option.description.length,3);const old=option.read();option.write(!old);equal(option.read(),!old);option.write(old);equal(option.read(),old);}
check(Object.keys(ini).every(k=>k.startsWith('MouseTweaks.ini:MouseTweaks:')),'never write other mod config');globals.delete('__SIRAN_MOD_SETTINGS');context.MT_CompatSettings(s);check(context.MT_CompatGate(s));
console.log(`With optional integration checks: ${cases} assertions passed`);
reset(2);mx=900;my=500;
let outdated=set(2,0,0,make(201,4));let sortedReplacement=set(2,0,0,make(202,3));s.mode=1;context.MT_Execute(s,outdated);equal(at(2,0,0),sortedReplacement.item,'sort changed source: no shift transfer');
context.MT_RunWheel(s,outdated,-1);equal(q(at(2,0,0)),3,'sort changed source: no wheel transfer');
held=make(202,2);s.mode=3;context.MT_Execute(s,outdated);equal(q(held),2,'sort changed source: no RMB transfer');equal(q(at(2,0,0)),3);held=undefined;
check(context.MT_CompatReport().includes('Detected JEI=false BO=false QoL=false'),'missing optional mods reported safely');
console.log(`With stale slot protection: ${cases} assertions passed`);
const functionalNativeFns=Object.fromEntries(Object.entries(s).filter(([k,v])=>k.endsWith('Fn')&&typeof v==='function')); 
context.asset_get_index=k=>assets.get(k)??-1;
assets.set('container_get_forbidden_item_types',350);
for (const name of ['container_item_move_position','container_item_pickup','container_item_drop_one','net_is_connected']) {
  const index=assets.get(name);
  assets.delete(name);
  s.stopped=false;
  context.MT_Setup(s);
  check(s.stopped,`${name} missing: no inventory actions`);
  check(!s.ready);
  assets.set(name,index);
}
s.stopped=false;
context.MT_Setup(s);
check(s.ready);check(!s.stopped);equal(s.quantityKey,125);
console.log(`Seas of Fortune setup: ${cases} assertions passed`);

// Exercise actual registered lifecycle callbacks, not just individual functions.
const GUI=9000, RENDERER=9001, PRE=9002;
context.objGUIIngameController=GUI;
context.keyboard_check_pressed=()=>false;
context.vk_f6=117;context.vk_f7=118;context.vk_f8=119;context.vk_f9=120;context.vk_f10=121;context.mouse_wheel_up=()=>false;context.mouse_wheel_down=()=>false;
context.mouse_check_button=()=>false;
context.window_has_focus=()=>true;
context.file_exists=()=>false;
context.ini_open=()=>{};context.ini_write_real=()=>{};context.ini_close=()=>{};
let diskTrace=[];let debugTrace=[];let created=0;let deferred=false;
context.show_debug_message=v=>debugTrace.push(v);
context.file_text_open_write=()=>{diskTrace=[];return 1;};
context.file_text_open_append=()=>1;
context.file_text_write_string=(_,v)=>diskTrace.push(v);
context.file_text_writeln=()=>{};context.file_text_close=()=>{};
context.ModInstance.Find=name=>objects.get(name==='MouseTweaks'?RENDERER:name==='MouseTweaks.PreDraw'?PRE:-4)??-4;
context.ModInstance.Exists=o=>context.instance_exists(o);
context.ModInstance.Create=(name,a,b,c,draw)=>{if(name==='MouseTweaks.PreDraw'){equal(draw,'MT_PreRender');objects.set(PRE,{depth:0});return;}equal(name,'MouseTweaks');equal(draw,'MT_Draw');created++;if(!deferred)objects.set(RENDERER,{depth:0});};
context.method=(_self,index)=>{const name=[...assets].find(([k,v])=>v===index)?.[0];return name==='net_is_connected'||name==='container_get_open'?()=>false:()=>undefined;};
function freshBoot(){globals.delete('__MouseTweaks');objects.delete(GUI);objects.delete(RENDERER);objects.delete(PRE);const st=context.MT_State();st.scan.passive=false;return st;}
let boot=freshBoot();
hooks.update();equal(boot.loadEvents,0);equal(boot.initPhase,'waiting-world');check(!boot.ready);equal(created,0);check(diskTrace.some(l=>l.includes('First update')));
hooks.update();equal(boot.initAttempts,0);equal(created,0);
context.MT_Report(boot);check(clipboard.includes('Initialization incomplete'));check(clipboard.includes('loadEvents=0'));
objects.set(GUI,{depth:-2000});hooks.update();check(boot.ready);equal(boot.initPhase,'ready');equal(boot.initAttempts,1);equal(created,1);equal(boot.renderer.depth,-2001);equal(boot.preRenderer.depth,-1999);check(!boot.stopped);equal(boot.sessionFaults,0);
hooks.update();equal(created,1);equal(boot.initAttempts,1);hooks.load();equal(boot.loadEvents,1);check(boot.ready,'late load event does not clear active state');
objects.delete(GUI);objects.delete(RENDERER);hooks.update();equal(boot.initPhase,'waiting-world');hooks.world();equal(boot.worldEvents,1);objects.set(GUI,{depth:-2000});hooks.update();equal(created,2);equal(boot.initPhase,'ready');equal(boot.initAttempts,1);
boot=freshBoot();deferred=true;objects.set(GUI,{depth:-2000});hooks.load();hooks.update();equal(boot.initPhase,'renderer');equal(created,3);hooks.update();equal(created,3,'no duplicate renderer creation while pending');objects.set(RENDERER,{depth:0});hooks.update();equal(boot.initPhase,'ready');equal(created,3);check(!boot.stopped);deferred=false;
boot=freshBoot();objects.set(GUI,{depth:-2000});const savedCreate=context.ModInstance.Create;context.ModInstance.Create=()=>{throw Error('renderer unavailable');};hooks.update();check(boot.stopped);check(boot.status.includes('renderer unavailable'));check(diskTrace.some(l=>l.includes('Initialization failed at renderer')));context.ModInstance.Create=savedCreate;
boot=freshBoot();objects.set(GUI,{depth:-2000});const savedIndex=assets.get('container_item_pickup');assets.delete('container_item_pickup');hooks.update();check(boot.stopped);check(!boot.ready);check(diskTrace.some(l=>l.includes('Required native function unavailable')));equal(created,3);assets.set('container_item_pickup',savedIndex);
console.log(`Lifecycle and startup diagnostics: ${cases} assertions passed`);

globals.set('__MouseTweaks',s);Object.assign(s,functionalNativeFns);s.stopped=false;s.ready=true;s.gamepadFn=()=>false;s.gamepadRelease=false;s.gamepadBlocked=false;s.compatHeld=false;
context.mouse_check_button=()=>false;context.keyboard_check=()=>false;context.ModInstance.Find=()=>-4;context.ModInstance.Exists=()=>false;context.device_mouse_x_to_gui=()=>500;context.device_mouse_y_to_gui=()=>500;
reset();held=make(201,36);s.mode=5;s.spreadCaptured=true;s.spreadQty=36;s.filter=held;
for(let k=0;k<9;k++)context.MT_SpreadSelect(s,{c:1,i:k%4,j:Math.floor(k/4),item:undefined});
context.MT_SpreadSelect(s,{c:1,i:0,j:0,item:undefined});equal(s.spread.length,9);check(context.MT_SpreadCommit(s));for(let k=0;k<9;k++)equal(q(at(1,k%4,Math.floor(k/4))),4);equal(held,undefined);equal(total(201),36);
reset();held=make(201,10);s.mode=5;s.spreadCaptured=true;s.spreadQty=10;s.filter=held;for(let i=0;i<3;i++)context.MT_SpreadSelect(s,{c:1,i,j:1,item:undefined});check(context.MT_SpreadCommit(s));for(let i=0;i<3;i++)equal(q(at(1,i,1)),3);equal(q(held),1);equal(total(201),10);
reset();held=make(201,10);s.mode=5;s.spreadCaptured=true;s.spreadQty=10;s.filter=held;let favSpread=set(1,0,1,make(201,4,{favorite:true}));context.MT_SpreadSelect(s,favSpread);equal(s.spread.length,0);context.MT_SpreadSelect(s,{c:1,i:1,j:1,item:undefined});set(1,1,1,make(202,3));check(!context.MT_SpreadCommit(s));equal(q(held),10);equal(q(at(1,1,1)),3);
reset();set(1,0,1,make(201,8));context.MT_Wheel(s,{c:1,i:0,j:0,item:undefined},1);equal(q(at(1,0,0)),1);equal(q(at(1,0,1)),7);context.MT_Wheel(s,{c:1,i:0,j:0,item:at(1,0,0)},1);equal(q(at(1,0,0)),2);equal(q(at(1,0,1)),6);equal(total(201),8);context.MT_Wheel(s,{c:1,i:0,j:0,item:at(1,0,0)},-1);equal(q(at(1,0,0)),1);equal(q(at(1,0,1)),7);
reset();held=make(201,12);s.mode=5;s.spreadCaptured=true;s.spreadQty=12;s.filter=held;context.MT_SpreadSelect(s,{c:1,i:0,j:1,item:undefined});let connected=true,down=true;s.gamepadFn=()=>connected;context.mouse_check_button=k=>k===0&&down;check(context.MT_GamepadBlocked(s));equal(s.mode,0);equal(s.spread.length,0);equal(q(held),12);connected=false;check(context.MT_GamepadBlocked(s));down=false;check(!context.MT_GamepadBlocked(s));check(!s.left);check(!s.gamepadRelease);
let calls=[];let nav={anchor_add:(x,y)=>calls.push([x,y])};const original=nav.anchor_add;let navCalls=0;s.navFn=()=>{navCalls++;return nav;};s.anchorUnavailable=false;s.frame=105;context.MT_BeginAnchors(s);equal(nav.anchor_add,original,'native instance method untouched');nav.anchor_add(100,200);nav.anchor_add(140,200);equal(calls.length,2);equal(s.anchors.length,0);equal(navCalls,0,'no call to unverified nav getter');context.MT_EndAnchors(s);equal(nav.anchor_add,original);
reset();let points=[];for(let j=0;j<2;j++)for(let i=0;i<4;i++)points.push({x:100+i*40,y:200+j*40});let grids=context.MT_RectCandidates(points,4,2);equal(grids.length,1);s.gridKnown=[];s.grids=[];check(!context.MT_BindGrid(s,grids[0],1,1,undefined,100,200),'unverified geometry cannot intercept');let exact=set(1,0,1,make(201,4));check(context.MT_BindGrid(s,grids[0],1,1,exact,100,200));s.grids=[];check(context.MT_BindGrid(s,grids[0],1,1,undefined,140,200));let geom=context.MT_GridSlot(grids[0],140,200);equal(geom.i,1);equal(geom.j,1);equal(geom.item,undefined);check(!context.MT_BindGrid(s,grids[0],1,1,exact,140,200),'mismatch invalidates geometry');equal(s.gridKnown.length,0);
console.log(`With spread, geometry, wheel and gamepad checks: ${cases} assertions passed`);

reset();let staticCalls=[];let proto={anchor_add:(x,y)=>staticCalls.push([x,y])};let inherited=Object.create(proto);let savedStatic=proto.anchor_add;s.navFn=()=>inherited;s.anchorUnavailable=false;s.frame++;context.MT_BeginAnchors(s);equal(proto.anchor_add,savedStatic,'constructor static method unchanged');check(!Object.hasOwn(inherited,'anchor_add'),'no instance shadow');inherited.anchor_add(140,200);equal(staticCalls.length,1);equal(s.anchors.length,0);context.MT_EndAnchors(s);equal(proto.anchor_add,savedStatic,'static method still unchanged');console.log(`Total ${cases} simulated assertions passed`);

// Diagnostics are a passive observer of already acquired values. No additional game calls.
const dstate=context.MT_DiagState();s.diag=dstate;
context.mouse_wheel_up=()=>true;context.mouse_wheel_down=()=>false;
context.keyboard_check=()=>false;context.window_has_focus=()=>true;
context.mouse_check_button=()=>false;
s.ready=true;s.initPhase='ready';s.status='Inventory open';s.frame=200;
let nativeBefore=nativeCalls.length;
let signalBefore=globals.get('__K_MENU_LEFT_CLICK_PRESSED');
const oldPicked=s.pickedFn, oldItemGet=context.Item.GetProperty, oldGet=context.Container.GetItem;
let reads=0; const noRead=()=>{reads++;throw Error('unexpected native getter');};
s.pickedFn=noRead;context.Item.GetProperty=noRead;context.Container.GetItem=noRead;
context.MT_DiagSample(s,'update-enter');
check(dstate.ring.some(x=>x.includes('Up/Down=false/false/false/false/false/true/false')),'raw wheel up observed');
check(dstate.ring.some(x=>x.includes('update-enter-signals')&&x.includes('__K_MENU_LEFT_CLICK_PRESSED=')),'native signals captured');
context.MT_DiagNative(s,'pickup','before',{c:1,i:0,j:0,item:undefined});
context.MT_DiagItem(s,make(201,3));
equal(reads,0,'diagnostics do not call game getters');
equal(dstate.errors,0,'input sampling successful');
equal(nativeCalls.length,nativeBefore,'diagnostic sample does not mutate inventory');
equal(globals.get('__K_MENU_LEFT_CLICK_PRESSED'),signalBefore,'diagnostic sample does not clear native signals');
s.pickedFn=oldPicked;context.Item.GetProperty=oldItemGet;context.Container.GetItem=oldGet;
context.mouse_wheel_up=()=>false;
context.MT_DiagSample(s,'update-exit');let countBefore=dstate.count;
context.MT_DiagSample(s,'update-exit');equal(dstate.count,countBefore,'unchanged sample deduplicated');
context.MT_DiagRecord(s,'distinct','x',true);let distinctCount=dstate.count;
context.MT_DiagRecord(s,'distinct','x',true);equal(dstate.count,distinctCount);
context.MT_DiagRecord(s,'distinct','x',false);equal(dstate.count,distinctCount+1,'repeated discrete event retained');
context.MT_DiagRecord(s,'long','x'.repeat(5000),false);check(dstate.ring.at(-1).includes('[truncated]'));
let outputFiles=new Map(),fileCounter=0,handles=new Map();
context.file_text_open_write=name=>{outputFiles.set(name,'');handles.set(++fileCounter,name);return fileCounter;};
context.file_text_open_append=name=>{if(!outputFiles.has(name))outputFiles.set(name,'');handles.set(++fileCounter,name);return fileCounter;};
context.file_text_write_string=(h,v)=>{const n=handles.get(h);outputFiles.set(n,outputFiles.get(n)+v);};
context.file_text_close=h=>handles.delete(h);
context.MT_DiagFlush(s,true);check(outputFiles.get('MouseTweaks-trace.txt').includes('update-enter'));equal(dstate.tracePending.length,0);
const firstTrace=outputFiles.get('MouseTweaks-trace.txt');
context.MT_DiagRecord(s,'later','entry',false);context.MT_DiagFlush(s,true);
check(outputFiles.get('MouseTweaks-trace.txt').startsWith(firstTrace),'trace appends instead of overwriting');
check(outputFiles.get('MouseTweaks-trace.txt').includes('later entry'));
for(let i=0;i<4200;i++)context.MT_DiagRecord(s,'ring',String(i),false);
equal(dstate.count,4096);check(dstate.dropped>0);check(dstate.tracePending.length<=512);
context.MT_DiagExport(s,'header\n',true);
const report=outputFiles.get('MouseTweaks-diagnostics.txt');check(report.includes('Detailed diagnostic v1'));check(report.includes('ring 4199'));check(!report.includes('] ring 0\n'));check(report.indexOf('] ring 200\n')<report.indexOf('] ring 4199\n'),'chronological ring export');check(clipboard.includes('ring 4199'));
const clipBackup=context.clipboard_set_text;context.clipboard_set_text=()=>{throw Error('clipboard locked');};context.MT_DiagExport(s,'header\n',true);check(dstate.exportError.includes('clipboard'));check(outputFiles.get('MouseTweaks-diagnostics.txt').includes('ring 4199'),'disk output survives clipboard failure');context.clipboard_set_text=clipBackup;
const oldSeq=dstate.seq;dstate.enabled=false;context.MT_DiagSample(s,'paused');context.MT_DiagRecord(s,'paused','not recorded',false);equal(dstate.seq,oldSeq);
console.log(`With diagnostic tracing, bounded buffers and export: ${cases} simulated assertions passed`);
const oldOpen=context.file_text_open_write, oldAppend=context.file_text_open_append, oldWrite=context.file_text_write_string;
dstate.enabled=true;
context.MT_DiagRecord(s,'retry','record',false);
context.file_text_open_append=()=>-1;
context.MT_DiagFlush(s,true);
check(dstate.traceError.includes('open'));check(dstate.tracePending.some(x=>x.includes('retry record')),'trace retained on failed open');
context.file_text_open_append=oldAppend;
context.MT_DiagFlush(s,true);equal(dstate.traceError,'');equal(dstate.tracePending.length,0);
context.file_text_open_write=()=>-1;
context.MT_DiagExport(s,'header\n',true);
check(dstate.exportError.includes('open'));check(clipboard.includes('ring 4199'),'clipboard survives file open failure');
context.file_text_open_write=oldOpen;
context.file_text_write_string=()=>{throw Error('disk write failed');};
context.MT_DiagRecord(s,'write-retry','record',false);
context.MT_DiagFlush(s,true);check(dstate.traceError.includes('write'));check(dstate.tracePending.some(x=>x.includes('write-retry record')));equal(handles.size,0,'failed write closes handle');
context.file_text_write_string=oldWrite;
context.MT_DiagFlush(s,true);equal(dstate.tracePending.length,0);
// An event fault in a draw callback must not perform an inventory snapshot or open a file.
let writes=0;const actualOpen=context.file_text_open_write;context.file_text_open_write=()=>{writes++;throw Error('draw I/O');};
s.diag.faultSaved=false;s.diag.checkpointPending=false;s.mode=0;s.operation=0;
context.MT_EventFault(s,'draw','test fault');check(s.diag.checkpointPending);equal(writes,0);context.file_text_open_write=actualOpen;
check(!src.includes('variable_struct_set(_owner, "anchor_add"'),'no native method write anywhere in package');
console.log(`With I/O failure and receiver safety regressions: ${cases} simulated assertions passed`);

// Sound is per verified operation, uses actual container sound keys, and is optional.
reset(2);let sounds=[];s.soundFn=a=>sounds.push(a);s.soundRequests=0;s.soundErrors=0;
maps.set(1,new Map([[45,454],[46,453]]));maps.set(2,new Map([[45,975],[46,974]]));
s.mode=1;let sndA=set(1,0,0,make(201,4)),sndB=set(1,1,0,make(202,3));
context.MT_Execute(s,sndA);context.MT_Execute(s,sndB);
equal(sounds.length,2,'two stack moves request two sounds');equal(sounds[0],975);equal(sounds[1],975);equal(s.soundRequests,2);
let sndFav=set(1,2,0,make(201,1,{favorite:true}));context.MT_Execute(s,sndFav);equal(sounds.length,2,'rejection does not play sound');
context.MT_Execute(s,sndA);equal(sounds.length,2,'stale slot does not play sound');
reset();s.mode=2;held=make(201,3);let sndCollect=set(1,0,1,make(201,2));context.MT_Execute(s,sndCollect);equal(sounds.length,3);equal(sounds.at(-1),454);equal(q(held),5);
s.mode=3;context.MT_Execute(s,{c:1,i:1,j:1,item:undefined});equal(sounds.length,4);equal(sounds.at(-1),453);equal(q(held),4);
reset();let sndWheel=set(1,0,0,make(201,5));set(1,0,1,make(201,3));context.MT_RunWheel(s,sndWheel,-1);equal(sounds.length,5);equal(q(at(1,0,0)),4);context.MT_RunWheel(s,{c:1,i:0,j:0,item:at(1,0,0)},1);equal(sounds.length,6);equal(q(at(1,0,0)),5);equal(total(201),8);
s.soundFn=()=>{throw Error('audio failed');};context.MT_MoveFeedback(s,1,false);equal(s.soundErrors,1);equal(s.soundFn,undefined);check(!s.stopped,'audio failure does not stop inventory');

// The native GUI may move the stack on first press before the tooltip is produced.
reset(2);let beforeNative=set(2,0,0,make(201,6));let nextNative=set(2,1,0,make(202,2));s.mode=1;s.pressFrame=300;s.frame=301;s.pressX=60;s.pressY=30;s.snapshot=context.MT_Snapshot(s);
set(2,0,0,undefined);let afterNative=set(1,0,0,beforeNative.item);s.queuedSlot=afterNative;s.hover={slot:afterNative,frame:300,x:60,y:30};
check(context.MT_FirstNativeChanged(s,undefined));equal(s.queuedSlot,undefined);equal(s.firstSlot,undefined);equal(s.lastSlot,context.MT_SlotKey(afterNative));check(s.active);check(!s.pending);equal(q(at(1,0,0)),6);equal(total(201),6);
context.MT_Observe(s,afterNative,60,30);equal(s.queuedSlot,undefined,'same stale tooltip is not transferred back');context.MT_Observe(s,nextNative,100,30);equal(s.queuedSlot.item,nextNative.item,'drag can continue after first native click');
reset(2);let noNative=set(2,0,0,make(201,6));s.mode=1;s.pressFrame=400;s.frame=401;s.snapshot=context.MT_Snapshot(s);s.queuedSlot=noNative;check(!context.MT_FirstNativeChanged(s,undefined));equal(s.queuedSlot,noNative,'unchanged native state retains mod dispatch');
s.frame=402;set(2,0,0,undefined);check(!context.MT_FirstNativeChanged(s,undefined),'guard applies only to first frame');

// Direction is sampled once, not lost when the tooltip queue is not refreshed.
reset();let wheelA=set(1,0,0,make(201,5));let wheelB=set(1,1,0,make(202,2));s.frame=500;s.wheelOwnedFrame=500;s.wheelX=60;s.wheelY=30;s.wheelCandidate=wheelA;
equal(context.MT_WheelTarget(s,undefined,60,30),wheelA,'unchanged verified wheel candidate survives missing tooltip');equal(context.MT_WheelTarget(s,wheelB,60,30),undefined,'conflicting candidate rejected');equal(context.MT_WheelTarget(s,undefined,70,30),undefined,'moving cursor rejects prior candidate');
set(1,0,0,undefined);equal(context.MT_WheelTarget(s,undefined,60,30),undefined,'changed item rejects prior candidate');
context.mouse_wheel_up=()=>true;context.mouse_wheel_down=()=>false;context.MT_CaptureWheel(s);equal(s.rawWheel,1);check(s.rawWheelUp);check(!s.rawWheelDown);
context.mouse_wheel_up=()=>false;context.mouse_wheel_down=()=>true;context.MT_CaptureWheel(s);equal(s.rawWheel,-1);check(!s.rawWheelUp);check(s.rawWheelDown);
context.mouse_wheel_up=()=>true;context.MT_CaptureWheel(s);equal(s.rawWheel,0,'conflicting raw pulses are not reinterpreted');
context.mouse_wheel_up=()=>false;context.mouse_wheel_down=()=>false;context.MT_CaptureWheel(s);equal(s.rawWheel,0);
context.MT_Reset(s);equal(s.wheelCandidate,undefined);
console.log(`With per-operation feedback, first-click and wheel regressions: ${cases} simulated assertions passed`);

// Read-only runtime scanner: real field/key traversal, metadata, recursion, redaction and passive lifecycle.
const scanMap=90000, scanItem=90001, scanGrid=90002, scanList=90003, scanRegistry=90004;
const scanGrids=new Map([[scanGrid,[[scanItem,undefined],[undefined,scanItem]]]]);
const scanLists=new Map([[scanList,[scanMap,scanItem]]]);
maps.set(scanMap,new Map([[0,17],[9,2],[10,3],[45,1234],[46,1235],[77,scanGrid],[78,scanList],[79,scanMap],['private-key','private-value']]));
maps.set(scanItem,new Map([[0,2],[6,999],[125,12]]));
const scannerMethod=()=>{throw Error('scanner must not invoke discovered method')};
maps.set(scanRegistry,new Map([['container_item_move',{argCount:2,fn:scannerMethod}],['ds_map_size',scannerMethod],['auth_token','not exported']]));
const existingString=context.string;
context.string=v=>v===scanMap||v===scanItem||v===scanRegistry?`ref ds_map ${v}`:v===scanGrid?`ref ds_grid ${v}`:v===scanList?`ref ds_list ${v}`:existingString(v);
context.string_pos=(a,b)=>b.indexOf(a)+1;context.string_lower=s=>s.toLowerCase();context.is_string=v=>typeof v==='string';
context.variable_struct_get_names=o=>Object.keys(o);context.variable_instance_get_names=o=>Object.keys(o);context.instance_number=o=>objects.has(o)?1:0;
context.ds_type_grid=2;context.ds_type_list=3;context.ds_exists=(v,t)=>t===2?scanGrids.has(v):t===3?scanLists.has(v):maps.has(v)||containers.has(v);
context.ds_map_size=v=>maps.get(v)?.size??0;context.ds_map_find_first=v=>maps.get(v)?.keys().next().value;context.ds_map_find_next=(v,k)=>{const a=[...(maps.get(v)?.keys()??[])];return a[a.indexOf(k)+1];};
context.ds_grid_width=v=>scanGrids.get(v)[0].length;context.ds_grid_height=v=>scanGrids.get(v).length;context.ds_grid_get=(v,i,j)=>scanGrids.get(v)[j][i];
context.ds_list_size=v=>scanLists.get(v).length;context.ds_list_find_value=(v,i)=>scanLists.get(v)[i];
context.method_get_index=v=>v===scannerMethod?9876:1234;context.method_get_self=()=>({});
const cycle={x:22};cycle.self=cycle;
globals.set('__INVENTORY',scanMap);globals.set('__CONTAINER__HOVER_CONTAINER',scanMap);globals.set('__CONTAINER__HOVER_ITEM_MAP',scanItem);globals.set('__CONTAINER__PICKED_ITEM_MAP',scanItem);
globals.set('__CONTAINER__HOVER_ITEM_MAP_UPDATED',true);globals.set('__CONTAINER_SURFACE_ITEM_QUEUE',{itemMap:scanItem});
globals.set('__PLAYER_INFO',{container:scanMap,playerName:'do-not-export',account_id:777777});globals.set('__GAMEPADNAV',cycle);globals.set('__QUICKSLOT',{selected:3,selectedShow:3});globals.set('live_api_func_map',scanRegistry);globals.set('Container',{GetItem:scannerMethod});
globals.set('live_live_globals',{Container:{Exists:scannerMethod},secret_token:'hidden'});
objects.set(GUI,{depth:-2000,container:scanMap,geometry:[1,2,3,4],password:123456,method:scannerMethod});
const oldAssetLookup=context.asset_get_index;context.asset_get_index=name=>name==='objGUIIngameController'?GUI:name==='container_item_move'?9876:oldAssetLookup(name);
const oldScanGet=context.Container.GetItem, oldItemRead=context.Item.GetProperty;let scannerNativeInvocations=0;
context.Container.GetItem=context.Item.GetProperty=()=>{scannerNativeInvocations++;throw Error('scanner must read raw metadata only');};
s.scan=context.MT_ScanState();check(s.scan.passive,'scanner defaults to native-only');s.frame=2000;s.diag=context.MT_DiagState();
const rawDump=context.MT_ScanBuild(s,'fixture',true);
check(rawDump.includes('global.__INVENTORY = ref ds_map 90000 map size='),'actual map traversal');
check(rawDump.includes('global.__INVENTORY[9] = 2'));check(rawDump.includes('global.__INVENTORY[10] = 3'));
check(rawDump.includes('grid 2x2'));check(rawDump.includes('list size=2'));check(rawDump.includes('alias of global.__INVENTORY'),'cyclic/aliased maps not repeatedly expanded');
check(rawDump.includes('global.__GAMEPADNAV.self = alias of global.__GAMEPADNAV'),'cyclic structs');
check(rawDump.includes('method index=9876 receiver=struct'),'method identity without invocation');
check(rawDump.includes('object.objGUIIngameController index=9000 instances=1'));check(rawDump.includes('.geometry = array size=4'));
check(rawDump.includes('script.container_item_move index=9876'));check(rawDump.includes('registry.live_api_func_map.key=container_item_move'));
check(rawDump.includes('registry.live_api_func_map.entry.container_item_move.argCount = 2'));
check(rawDump.includes('registry.live_live_globals.key=Container'));check(rawDump.includes('global.Container.GetItem = method index=9876'));check(rawDump.includes('api.Container = struct fields='));
check(rawDump.includes('global.__PLAYER_INFO.container'));check(!rawDump.includes('do-not-export'));check(!rawDump.includes('777777'));check(!rawDump.includes('123456'));check(!rawDump.includes('private-value'));check(!rawDump.includes('private-key'));check(!rawDump.includes('not exported'));check(!rawDump.includes('hidden'));
check(rawDump.includes('errors=0'),'snapshot succeeds in fixture');equal(scannerNativeInvocations,0);
// Bounded and recoverable export, with all snapshots kept in the same file.
context.MT_ScanCapture(s,'first',true,true);check(s.scan.catalogWritten);check(clipboard.includes('=== Mouse Tweaks runtime scan v1 ==='));check(outputFiles.get('MouseTweaks-runtime-scan.txt').includes('label=first'));
context.MT_ScanCapture(s,'second',false,false);check(outputFiles.get('MouseTweaks-runtime-scan.txt').includes('label=first'));check(outputFiles.get('MouseTweaks-runtime-scan.txt').includes('label=second'));equal(s.scan.count,2);
const oldScannerClipboard=context.clipboard_set_text;context.clipboard_set_text=()=>{throw Error('clipboard locked');};context.MT_ScanCapture(s,'clipboard failure',false,true);check(outputFiles.get('MouseTweaks-runtime-scan.txt').includes('label=clipboard failure'));check(s.scan.error.includes('clipboard'));context.clipboard_set_text=oldScannerClipboard;
const oldScannerAppend=context.file_text_open_append;context.file_text_open_append=()=>-1;context.MT_ScanCapture(s,'disk failure',false,true);check(clipboard.includes('label=disk failure'));check(s.scan.error.includes('open failed'));context.file_text_open_append=oldScannerAppend;
// Runtime phase sampling logs the real native hover, including empty cells and original wheel pulses.
context.mouse_check_button=()=>false;context.keyboard_check=()=>false;context.mouse_wheel_up=()=>true;context.mouse_wheel_down=()=>false;
context.MT_ScanHover(s,'renderer-post');check(s.diag.ring.some(x=>x.includes('runtime-hover-renderer-post')&&x.includes('i=2 j=3')&&x.includes('wheel-phase=true/false')));
globals.set('__CONTAINER__HOVER_ITEM_MAP',undefined);globals.set('__CONTAINER_SURFACE_ITEM_QUEUE',undefined);context.mouse_wheel_up=()=>false;context.MT_ScanHover(s,'renderer-post');check(s.diag.ring.some(x=>x.includes('runtime-hover-renderer-post')&&x.includes('hover=undefined')&&x.includes('i=2 j=3')));
// Passive mode never calls gameplay API initialization or processes input, and release gate blocks a half-completed gesture.
const oldReady=context.MT_EnsureReady;let readinessCalls=0;context.MT_EnsureReady=()=>{readinessCalls++;return false;};
const oldObservers=context.MT_ScanEnsureObservers;context.MT_ScanEnsureObservers=()=>{};s.scan.catalogWritten=false;
context.keyboard_check_pressed=()=>false;globals.set('__K_MENU_LEFT_CLICK_PRESSED',true);context.mouse_check_button=()=>true;
context.MT_UpdateFrame(s);context.MT_PreDraw();context.MT_Draw();equal(readinessCalls,0);equal(globals.get('__K_MENU_LEFT_CLICK_PRESSED'),true);equal(scannerNativeInvocations,0);
context.MT_ScanToggle(s);check(!s.scan.passive);check(s.scan.resumeGate);context.MT_UpdateFrame(s);equal(readinessCalls,0);context.mouse_check_button=()=>false;context.MT_UpdateFrame(s);check(!s.scan.resumeGate);equal(readinessCalls,0);context.MT_UpdateFrame(s);equal(readinessCalls,1);
context.MT_EnsureReady=oldReady;context.MT_ScanEnsureObservers=oldObservers;context.Container.GetItem=oldScanGet;context.Item.GetProperty=oldItemRead;context.asset_get_index=oldAssetLookup;
console.log(`With read-only runtime scanner and passive lifecycle: ${cases} simulated assertions passed`);

// A numeric value coinciding with a DS id must not grant access to that map.
const rawNumber=90123;
maps.set(rawNumber,new Map([[0,424242]]));
const originalExists=context.ds_exists, originalMapSize=context.ds_map_size;
let unexpectedDSReads=0;
context.ds_exists=(v,t)=>{if(v===rawNumber)unexpectedDSReads++;return originalExists(v,t);};
context.ds_map_size=v=>{if(v===rawNumber)unexpectedDSReads++;return originalMapSize(v);};
const scanNode={out:'',nodes:[],seen:[],omitted:0,errors:0,cut:false,full:true,owner:s,probes:[]};
context.MT_ScanValueSafe(scanNode,{path:'test.numeric',value:rawNumber,level:0,hint:'map'});
check(scanNode.out.includes('not a verified typed map reference'));
check(!scanNode.out.includes('424242'));
check(!context.MT_ScanMapRef(rawNumber));
equal(context.MT_ScanHoverItem(s,rawNumber),'unverified reference');
equal(unexpectedDSReads,0,'raw integers never dereferenced by scanner');
check(context.MT_ScanMapRef(scanMap),'typed live map accepted');
context.ds_exists=originalExists;context.ds_map_size=originalMapSize;
// Redact sensitive map keys before reading their values.
maps.get(scanMap).set('auth_token',525252);
const scanRedacted=context.MT_ScanBuild(s,'redaction',true);
check(!scanRedacted.includes('525252'));
check(scanRedacted.includes('= redacted'));
maps.get(scanMap).delete('auth_token');
// A checkpoint must precede the first risky reflection call, not follow it.
const originalNames=context.variable_instance_get_names;
const probeAssetLookup=context.asset_get_index;
context.asset_get_index=name=>name==='objGUIIngameController'?GUI:probeAssetLookup(name);
let checkpointSeen=false;
context.variable_instance_get_names=o=>{
 checkpointSeen=s.report.some(x=>x.includes('Scan probe BEGIN variable_instance_get_names'));
 return originalNames(o);
};
context.MT_ScanBuild(s,'probe-order',true);
check(checkpointSeen,'first-use checkpoint precedes instance introspection');
context.variable_instance_get_names=originalNames;context.asset_get_index=probeAssetLookup;
// Startup and F7/F8 do not initiate reflection until an explicit full scan.
const actualCapture=context.MT_ScanCapture,actualObservers=context.MT_ScanEnsureObservers,actualContext=context.MT_ScanContext;
let captureCount=0,observerCount=0,contextCount=0;
context.MT_ScanCapture=()=>{captureCount++;};context.MT_ScanEnsureObservers=()=>{observerCount++;};context.MT_ScanContext=()=>{contextCount++;return 'changed';};
s.scan=context.MT_ScanState();s.frame=2500;
context.vk_f9=120;context.vk_f10=121;
context.keyboard_check_pressed=k=>k===context.vk_f7||k===context.vk_f8;
context.MT_UpdateFrame(s);equal(captureCount,0,'F7/F8 before F9 do not initiate scan');equal(observerCount,0);equal(contextCount,0);
context.keyboard_check_pressed=k=>k===context.vk_f9;
const savedGui=objects.get(GUI);objects.delete(GUI);context.MT_UpdateFrame(s);equal(captureCount,0,'F9 unavailable outside world');objects.set(GUI,savedGui);
context.MT_UpdateFrame(s);equal(captureCount,1,'F9 requests explicit full scan in world');
s.scan.catalogWritten=true;context.keyboard_check_pressed=()=>false;s.scan.contextFrame=-1;context.MT_UpdateFrame(s);equal(captureCount,1,'context change does not auto recurse');check(contextCount>0);check(observerCount>0);
context.MT_ScanCapture=actualCapture;context.MT_ScanEnsureObservers=actualObservers;context.MT_ScanContext=actualContext;
console.log(`With typed-reference, startup gate and checkpoint regressions: ${cases} simulated assertions passed`);
