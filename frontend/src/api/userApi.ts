import { apiLayer } from "./apiLayer";

export interface UserRegisterPayload {
  firtName: string;
  lastName: string;
  email: string;
  password: string;
}

export interface UserRegisterResponse {
  id: string;
  firtName: string;
  lastName: string;
  email: string;
}

export interface User {
  id: string;
  firtName: string;
  lastName: string;
  email: string;
  createdAt?: string;
  updatedAt?: string;
}

export const userApi = {
  createUser: (payload: UserRegisterPayload) => {
    return apiLayer<UserRegisterResponse>("/users/register", {
      method: "POST",
      data: payload,
    });
  },

  getUsers: () => {
    return apiLayer<User[]>("/users", {
      method: "GET",
    });
  },

  getUserByEmail: (email: string) => {
    return apiLayer<User>("/users", {
      method: "GET",
      params: { email },
    });
  },
};
