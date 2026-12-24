//
// Created by liaoy on 2020/11/30.
//

#ifndef _HRV_INDEX_H
#define _HRV_INDEX_H

/**
 * RRI: the input RRI array (input)
 * len: length of the RRI array (input)
 * heavy_load: load index (higher is worse, output)
 * pressure: stress index (higher is worse, output)
 * HRV_norm: HRV index (higher is better, output)
 * body: body index (higher is better, output)
 * Returns: 0 OK, -1 error
 * */
int hrv_norm(const float RRI[], int len, float *heavy_load, float *pressure, float *HRV_norm, float *body);


void hrv_norm_init(void);

int get_hrv_norm(float RRI, float *heavy_load, float *pressure, float *HRV_norm, float *body);

#endif //_HRV_INDEX_H
