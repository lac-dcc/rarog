import json
import os

allocation_type = os.environ.get('ALLOCATION_TYPE', 'dynamic')
tmp_results_path = os.environ.get('TMP_RESULTS_PATH', '/'.join(['tmp', allocation_type]))
json_results_path = os.environ.get('JSON_RESULTS_PATH', '.')
model_name = os.environ.get('MODEL_NAME', 'model_1')

model = '/'.join([tmp_results_path, model_name])


lowering_log = model+'_lowering.log'
compile_logs = [model+'_translation.log', model+'_compilation.log']
execution_log = model+'_execution.log'
memory_log = model+'.log'

dt = {allocation_type : {}}

### Statistics

with open(s_lowering_log,'r') as f:
    a = f.readlines()
    t = float(a[0].split()[-1])
    dt[allocation_type]['mlir_lowering_time'] = t
    dt[allocation_type]['total_compilation_time'] = t

for i in s_compile_logs:
    with open(i, 'r') as f:
        a = f.readlines()
        dt[allocation_type]['total_compilation_time'] += float(a[0].split()[-1])

with open(s_execution_log, 'r') as f:
    a = f.readlines()
    dt[allocation_type]['execution_time'] = float(a[0].split()[-1])
    dt[allocation_type]['total_memory'] = round(float(a[1].split()[-1])/1024.0,2)

with open(s_memory_log, 'r') as f:
    a = f.readlines()
    dt[allocation_type]['total_buffer_memory'] = round(float(int(a[0].split()[-1]))/(1024.0*1024.0),2)
    dt[allocation_type]['buffer_memory'] = dt['static']['total_buffer_memory']

json.dump(dt, open('/'.join([json_results_path, allocation_type, model_name+'.json']), 'w'))

# with open(d_memory_log, 'r') as f:
#     a = f.readlines()
#     min_pos = 0xffffffffffffffff
#     max_pos = 0
#     intervals = []
#     for l in a:
#         if l.split()[0] == 'malloc':
#             st = int(l.split()[1],0)
#             ed = st + int(l.split()[2])
#             min_pos = min(min_pos, st)
#             max_pos = max(max_pos, ed)
#             intervals.append((st, ed))
#     aux_l = 0
#     aux_r = 0
#     used_memory = 0
#     for (l,r) in sorted(intervals):
#         if l > aux_r:
#             used_memory += aux_r-aux_l
#             aux_l = l
#             aux_r = r
#         else:
#             aux_r = max(r, aux_r)
#     dt['dynamic']['total_buffer_memory'] = round(float(max_pos-min_pos)/(1024.0*1024.0),2)
#     dt['dynamic']['buffer_memory'] = round(float(used_memory + aux_r - aux_l)/(1024.0*1024.0),2)