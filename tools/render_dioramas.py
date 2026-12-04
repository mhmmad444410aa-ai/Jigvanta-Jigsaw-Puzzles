# Render original 3D toy dioramas with Blender, no network assets required.
import bpy, math, pathlib
from mathutils import Vector
OUT=pathlib.Path.cwd()/'art/kids'
OUT.mkdir(parents=True,exist_ok=True)
def mat(name,c,rough=.37):
    m=bpy.data.materials.new(name);m.diffuse_color=(*c,1);m.use_nodes=True
    p=m.node_tree.nodes.get('Principled BSDF');p.inputs['Base Color'].default_value=(*c,1);p.inputs['Roughness'].default_value=rough
    return m
def apply(o,m):
    o.data.materials.append(m);return o
def ball(p,s,m):
    bpy.ops.mesh.primitive_uv_sphere_add(segments=32,ring_count=16,location=p);o=bpy.context.object;o.scale=s
    for f in o.data.polygons:f.use_smooth=True
    return apply(o,m)
def box(p,s,m,b=.12):
    bpy.ops.mesh.primitive_cube_add(size=1,location=p);o=bpy.context.object;o.dimensions=s;bpy.ops.object.transform_apply(location=False,rotation=False,scale=True)
    if b>0:
        mod=o.modifiers.new('Rounded toy edges','BEVEL');mod.width=b;mod.segments=4;o.modifiers.new('Normals','WEIGHTED_NORMAL')
    return apply(o,m)
def cyl(p,r,d,m,rot=(0,0,0)):
    bpy.ops.mesh.primitive_cylinder_add(vertices=48,radius=r,depth=d,location=p,rotation=rot);o=bpy.context.object
    mod=o.modifiers.new('Soft rim','BEVEL');mod.width=.05;mod.segments=3;o.modifiers.new('Normals','WEIGHTED_NORMAL');return apply(o,m)
def aim(o,p):o.rotation_euler=(Vector(p)-o.location).to_track_quat('-Z','Y').to_euler()
def scene(kind):
    bpy.ops.object.select_all(action='SELECT');bpy.ops.object.delete(use_global=False)
    cream=mat('Cream',(.94,.78,.52)); red=mat('Coral',(.8,.13,.09)); teal=mat('Teal',(.04,.49,.46)); blue=mat('Blue',(.08,.28,.66)); yellow=mat('Honey',(.95,.52,.06)); green=mat('Grass',(.24,.53,.24)); dark=mat('Ink',(.035,.06,.09)); white=mat('Porcelain',(.93,.94,.87))
    box((0,0,-.32),(200,200,.3),mat('Backdrop',(.16,.29,.36)),0)
    cyl((0,0,0),4.3,.55,cream);cyl((0,0,.3),4.13,.2,green if kind!='space' else blue)
    if kind=='balloons':
        for x,y,z,m in [(-1.8,.1,3.0,red),(1.2,.8,3.9,teal),(2,-1.4,2.3,yellow)]:
            ball((x,y,z),(.92,.92,1.16),m)
            for a in [0,math.pi/2,math.pi,3*math.pi/2]:
                cyl((x+.28*math.cos(a),y+.28*math.sin(a),z-1.23),.025,.65,cream)
            box((x,y,z-1.65),(.7,.7,.45),cream,.08)
    elif kind=='train':
        for i,m in enumerate([red,teal,yellow]):
            x=-2.4+i*2.3;box((x,0,.95),(2,1.3,.9),m)
            box((x,0,1.65),(1.2,1.15,.85),cream if i else red)
            for y in [-.75,.75]:
                for dx in [-.65,.65]:cyl((x+dx,y,.58),.36,.18,dark,(math.pi/2,0,0))
        for y in [-.6,.6]:box((0,y,.43),(7.8,.1,.12),dark,.02)
    elif kind=='space':
        cyl((0,0,2),.67,2.6,white)
        bpy.ops.mesh.primitive_cone_add(vertices=48,radius1=.67,depth=1.2,location=(0,0,3.9));apply(bpy.context.object,red)
        ball((0,-.62,2.65),(.33,.12,.33),blue)
        for x,y,z,m in [(-2,1,2,yellow),(2,.6,3,teal),(1,-2,1.2,red)]:ball((x,y,z),(.65,.65,.65),m)
    elif kind=='fruit':
        cyl((0,0,.65),2.5,.45,cream)
        for x,y,z,m in [(-1,0,1.35,red),(1,.3,1.3,yellow),(0,1,1.4,teal),(0,-1.3,1.15,red)]:
            ball((x,y,z),(.8,.8,.75),m);cyl((x,y,z+.76),.08,.3,dark);ball((x+.25,y,z+.83),(.35,.14,.09),green)
    else:
        for x,y,h,m in [(-1.6,.5,1.5,red),(1.1,.8,2,teal),(0,-1.7,1.1,yellow)]:
            box((x,y,.4+h/2),(1.5,1.3,h),cream)
            bpy.ops.mesh.primitive_cone_add(vertices=4,radius1=1.2,depth=.9,location=(x,y,.4+h+.45),rotation=(0,0,math.pi/4));apply(bpy.context.object,m)
            box((x,y-.67,.85),(.43,.1,.8),dark,.05)
            box((x+.46,y-.68,1.35),(.3,.1,.32),blue,.04)
        for x,y in [(-3,-1),(3,0),(0,3)]:cyl((x,y,.9),.12,1,cream);ball((x,y,1.7),(.62,.62,.85),green)
        if kind=='garden':
            for i in range(12):
                a=i*math.pi/6;x=3.3*math.cos(a);y=3.3*math.sin(a)
                cyl((x,y,.75),.06,.7,green)
                for j in range(5):
                    b=j*math.pi*2/5;ball((x+.2*math.cos(b),y+.2*math.sin(b),1.15),(.18,.18,.12),red if i%2 else yellow)
                ball((x,y,1.2),(.15,.15,.1),cream)
    bpy.ops.object.camera_add(location=(10,-14,11));cam=bpy.context.object;aim(cam,(0,0,1.4));cam.data.type='ORTHO';cam.data.ortho_scale=11.4;bpy.context.scene.camera=cam
    for loc,power,size in [((1,-6,10),1800,7),((-6,2,6),1100,5),((4,5,8),1600,4)]:
        bpy.ops.object.light_add(type='AREA',location=loc);o=bpy.context.object;o.data.energy=power;o.data.shape='DISK';o.data.size=size;aim(o,(0,0,0))
    sc=bpy.context.scene;sc.render.engine='CYCLES';sc.cycles.samples=16;sc.cycles.use_denoising=True
    sc.world.use_nodes=True;sc.world.node_tree.nodes.get('Background').inputs[0].default_value=(.4,.45,.5,1);sc.world.node_tree.nodes.get('Background').inputs[1].default_value=.65;sc.render.resolution_x=1200;sc.render.resolution_y=800;sc.render.resolution_percentage=100
    sc.render.image_settings.file_format='PNG';sc.render.filepath=str(OUT/(kind+'_3d.png'));bpy.ops.render.render(write_still=True)
for k in ['balloons','garden','space','train','fruit','village']:scene(k)
