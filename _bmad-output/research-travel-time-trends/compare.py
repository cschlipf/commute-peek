"""Synthetic, descriptive comparison only; no provider calls or app changes.
Run: python3 _bmad-output/research-travel-time-trends/compare.py
Durations and timestamps are in minutes. No external dependencies.
"""
import json
from pathlib import Path
from statistics import mean, median


def ols(t, y):
    mt, my = mean(t), mean(y)
    return sum((a-mt)*(b-my) for a,b in zip(t,y))/sum((a-mt)**2 for a in t)


def sen(t, y):
    return median((y[j]-y[i])/(t[j]-t[i]) for i in range(len(t)) for j in range(i+1,len(t)))


def label(effect, threshold):
    return 'up' if effect > threshold else 'down' if effect < -threshold else 'flat'


cases = {
    'constant': [40]*6,
    'small oscillation': [40,41,40,41,40,41],
    'gradual rise': [40,40.5,41,41.5,42,42.5],
    'gradual fall': [42.5,42,41.5,41,40.5,40],
    'isolated last spike': [40,40,40,40,40,50],
    'isolated earlier spike': [40,50,40,40,40,40],
    'confirmed step': [40,40,40,45,45,45],
    'step now mostly plateau': [40,45,45,45,45,45],
    'reversal': [40,42,44,44,42,40],
    'slow rise long journey': [100,100.5,101,101.5,102,102.5],
}
rows=[]
for name,y in cases.items():
    t=[0,5,10,15,20,25]
    threshold=max(2,.05*median(y))  # proposed common slope-effect threshold
    effects={'current rule': y[-1]-mean(y[:-1]),
             'OLS': ols(t,y)*(t[-1]-t[0]),
             'Theil-Sen': sen(t,y)*(t[-1]-t[0]),
             'split means': mean(y[3:])-mean(y[:3])}
    labels={k:label(v,max(2,.05*mean(y[:-1])) if k=='current rule' else threshold) for k,v in effects.items()}
    rows.append({'case':name,'times':t,'durations':y,'threshold':threshold,
                 'effects':effects,'labels':labels})

# Same known slope with uneven actual times; the slope must remain 0.1.
t=[0,4,9,15,20,25]; y=[40+.1*a for a in t]
assert abs(ols(t,y)-.1)<1e-10 and abs(sen(t,y)-.1)<1e-10
by_name={r['case']:r for r in rows}
assert by_name['gradual rise']['labels']=={'current rule':'flat','OLS':'up','Theil-Sen':'up','split means':'flat'}
assert by_name['isolated last spike']['labels']['Theil-Sen']=='flat'
assert by_name['isolated last spike']['labels']['OLS']=='up'
assert by_name['step now mostly plateau']['labels']['Theil-Sen']=='flat'

out=Path(__file__).with_name('comparison.json')
out.write_text(json.dumps({'scope':'Synthetic examples, not field validation',
    'threshold_note':'Current rule unchanged; others use max(2 minutes, 5% median window duration). Slope methods multiply by observed span, not future horizon.',
    'rows':rows},indent=2)+'\n')
print('| Example | Current | OLS | Theil–Sen | Split means |')
print('|---|---|---|---|---|')
for r in rows:
    print('| '+r['case']+' | '+' | '.join(r['labels'].values())+' |')
print('Irregular-timestamp identity check passed. Wrote',out)
