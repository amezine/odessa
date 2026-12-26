#include "../dxdt.h"

int rhs(realtype t,N_Vector y,N_Vector ydot,void *f_data) {

	struct mData *data = (struct mData *) f_data;

	realtype Km_1,Km_2,Km_3,Km_4,Km_5,Km_6,k_1,k_2,k_3,k_4,k_5,k_6,k_7,k_8,k_9,k_10,k_11;

	realtype *state;
	realtype *Output;

	state = NV_DATA_S(y);
	Output = NV_DATA_S(ydot);

	Km_1 = data->p[0];
	Km_2 = data->p[1];
	Km_3 = data->p[2];
	Km_4 = data->p[3];
	Km_5 = data->p[4];
	Km_6 = data->p[5];
	k_1 = data->p[6];
	k_2 = data->p[7];
	k_3 = data->p[8];
	k_4 = data->p[9];
	k_5 = data->p[10];
	k_6 = data->p[11];
	k_7 = data->p[12];
	k_8 = data->p[13];
	k_9 = data->p[14];
	k_10 = data->p[15];
	k_11 = data->p[16];


	Output[0] = k_1 + k_2 * state[0] - k_3 * state[1] * state[0] / (state[0] + Km_1) - k_4 * state[2] * state[0] / (state[0] + Km_2);
	Output[1] = k_5 * state[0] - k_6 * state[1] / (state[1] + Km_3);
	Output[2] = k_7 * state[1] * state[2] * state[3] / (state[3] + Km_4) + k_8 * state[1] + k_9 * state[0] - k_10 * state[2] / (state[2] + Km_5) - k_11 * state[2] / (state[2] + Km_6);
	Output[3] = -k_7 * state[1] * state[2] * state[3] / (state[3] + Km_4) + k_11 * state[2] / (state[2] + Km_6);

	#ifdef NON_NEGATIVE
		return 0;
	#else
		return 0;
	#endif

};

