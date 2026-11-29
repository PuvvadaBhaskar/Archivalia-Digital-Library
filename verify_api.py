"""Run against a disposable local demo database. Python standard library only."""
import os, json, urllib.request, urllib.error, urllib.parse, uuid, datetime, time
BASE=os.getenv('BASE_URL','http://localhost:8080'); suffix=uuid.uuid4().hex[:10]; password='Test@12345'; count=0

def call(method,path,status,token=None,body=None):
    global count
    headers={'Accept':'application/json'}
    if token: headers['Authorization']='Bearer '+token
    if body is not None: headers['Content-Type']='application/json'
    req=urllib.request.Request(BASE+path, data=None if body is None else json.dumps(body).encode(),headers=headers,method=method)
    try:
        with urllib.request.urlopen(req,timeout=25) as r: code=r.status; raw=r.read()
    except urllib.error.HTTPError as e: code=e.code; raw=e.read()
    if code!=status: raise AssertionError(f'{method} {path}: expected {status}, got {code}: {raw.decode(errors="replace")[:500]}')
    count+=1; print(f'PASS {method} {path} -> {code}',flush=True)
    return json.loads(raw) if raw else None

def user(name):
    p={'username':name,'email':name+'@example.com','password':password}; call('POST','/auth/register',201,body=p)
    return call('POST','/auth/login',200,body={'username':name,'password':password})

for service in ['auth','books','borrows','fines']:
    doc=call('GET','/v3/api-docs/'+service,200); assert doc['components']['securitySchemes']['bearerAuth']['scheme']=='bearer'; assert doc['servers'][0]['url']=='/'
a=call('POST','/auth/login',200,body={'username':os.getenv('ADMIN_USERNAME','admin'),'password':os.getenv('ADMIN_PASSWORD','Admin@12345')})['token']
u=user('review_'+suffix); v=user('other_'+suffix); t=u['token']; uid=u['userId']; other=v['token']
call('GET','/auth/validate',200,t); call('GET','/books',401); call('GET','/books',401,'invalid.jwt.token')
b={'title':'Review Java '+suffix,'author':'Demo','isbn':str(uuid.uuid4().int % 10**13).zfill(13),'category':'Programming','description':'API test','totalCopies':3}
call('POST','/books',403,t,b); call('POST','/books',400,a,{}); bid=call('POST','/books',201,a,b)['id']; bp=f'/books/{bid}'
call('GET','/books',200,t); assert call('GET',bp,200,t)['availableCopies']==3
b['totalCopies']=5; assert call('PUT',bp,200,a,b)['availableCopies']==5
call('GET','/books/search?'+urllib.parse.urlencode({'title':b['title']}),200,t); call('GET','/books/instance',200,t)
call('PUT',bp+'/borrow',200,a); call('PUT',bp+'/return',200,a)
borrow=call('POST','/borrows',201,t,{'bookId':bid}); rid=borrow['id']; rp=f'/borrows/{rid}'
assert call('GET',bp,200,t)['availableCopies']==4
call('POST','/borrows',409,t,{'bookId':bid}); call('GET','/borrows',403,t); call('GET','/borrows',200,a); call('GET','/borrows/me',200,t); call('GET',rp,200,t); call('GET',rp,403,other); call('GET',f'/borrows/user/{uid}',200,t); call('GET','/borrows/instance',200,t)
call('DELETE',rp,409,a); call('PUT',rp+'/extend',200,t,{'days':7}); ret=call('PUT',rp+'/return',200,t); assert ret['borrow']['status']=='RETURNED'; assert ret['fine'] is not None, 'Fine reconciliation deferred'; assert call('GET',bp,200,t)['availableCopies']==5
call('PUT',rp+'/return',409,t)
f=call('POST','/fines',201,a,{'userId':uid,'bookId':bid,'fineAmount':100,'reason':'Demo damage'}); fp=f"/fines/{f['id']}"
call('GET','/fines',200,a); call('GET','/fines/me',200,t); call('GET',f'/fines/user/{uid}',200,t); call('GET','/fines/instance',200,t); call('GET',fp,200,t); call('GET',fp,403,other); call('PUT',fp,403,t,{'status':'PAID'}); assert call('PUT',fp,200,a,{'fineAmount':150})['fineAmount']==150; assert call('PUT',fp,200,a,{'status':'PAID'})['status']=='PAID'
# Isolated synthetic borrow ID for calculation contract (fine service accepts IDs across service boundaries).
q=urllib.parse.urlencode({'borrowId':int(uuid.uuid4().hex[:12],16)+1000000,'userId':uid,'bookId':bid,'dueDate':'2026-01-01','returnDate':'2026-01-06'}); calc=call('POST','/fines/calculate?'+q,200,a); assert calc['fineAmount']==50; assert call('POST','/fines/calculate?'+q,200,a)['id']==calc['id']
for fid in {f['id'],calc['id'],ret['fine']['id']}: call('DELETE',f'/fines/{fid}',200,a)
call('DELETE',rp,200,a); call('DELETE',bp,200,a); call('GET',bp,404,t)
print(f'ALL {count} HTTP assertions passed. Two registered test users remain.')
