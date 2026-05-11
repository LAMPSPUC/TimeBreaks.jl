import pandas as pd
import json
import ruptures as rpt
import numpy as np

from ruptures.metrics import hausdorff
from ruptures.metrics import precision_recall
from ruptures.metrics import randindex

#read csv 
data = pd.read_csv('paper_tests/simulation/aggregate_series.csv')
#read json 
with open('paper_tests/simulation/aggregated_break_points.json') as f:
    bpoints = json.load(f)

def evaluate_i(i, method):
    y_str = 'y' + str(i)
    y1 = list(data[y_str])
    #remove nan values
    y1 = [x for x in y1 if str(x) != 'nan']
    signal_t = []
    for i in range(len(y1)):
        signal_t.append([y1[i]])
    #convert y1 in numpy.ndarray 
    signal_t = np.array(signal_t)
    # detection
    if method == "pelt1":
        algo = rpt.Pelt(model="rbf", min_size=2, jump=1).fit(signal_t)
    elif method == "pelt2":
        algo = rpt.Pelt(model="l2", min_size=2, jump=1).fit(signal_t)
    elif method == "kernel1":
        algo = rpt.KernelCPD(kernel="rbf", min_size=2, jump=1).fit(signal_t)
    elif method == "kernel2":
        algo = rpt.KernelCPD(kernel="linear", min_size=2, jump=1).fit(signal_t)
    elif method == "bins1":
        algo = rpt.Binseg(model="l1").fit(signal_t)
    elif method == "bins2":
        algo = rpt.Binseg(model="l2").fit(signal_t)
    return algo.predict(pen=3)


methods_vec = ["pelt1", "pelt2", "kernel1", "kernel2", "bins1", "bins2"]
    


#create empty data frame with columns precision, recall, randindex, hausdorff
df_vec = []
for method in methods_vec:
    print(method)
    df = pd.DataFrame(columns=['precision', 'recall', 'randindex', 'hausdorff'])
    for i in range(1000):
        y_str = 'y' + str(i + 1)
        y1 = list(data[y_str])
        #remove nan values
        y1 = [x for x in y1 if str(x) != 'nan']
        bkps = bpoints[y_str]
        bkps = bkps + [len(y1)]
        result = evaluate_i(i + 1, method)
        p, r = precision_recall(bkps, result, 2)
        r_index = randindex(bkps, result)
        if len(result) == 1:
            hausd = len(y1)
        else:
            hausd = hausdorff(bkps, result)
        new_row = pd.DataFrame({'precision': [p], 'recall': [r], 'randindex': [r_index], 'hausdorff': [hausd]})
        df = pd.concat([df, new_row], ignore_index=True)
    df_vec.append(df)

# save df_vec in a csv file
for i in range(len(methods_vec)):
    df_vec[i].to_csv('paper_tests/simulation/results/' + methods_vec[i] + '.csv', index=False)