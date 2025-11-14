import axios, { AxiosError, AxiosRequestConfig } from "axios";

export interface Error {
  message?: string;
  statusCode?: number;
  [key: string]: any;
}

const API_URL = process.env.REACT_APP_API_URL?.startsWith("http")
  ? process.env.REACT_APP_API_URL
  : process.env.REACT_APP_API_URL || "/api";

const api = axios.create({
  baseURL: API_URL,
  headers: {
    "Content-Type": "application/json",
  },
});

api.interceptors.response.use(
  (response: any) => response,
  (error: AxiosError) => {
    const err: Error = {
      message: error.message,
      statusCode: error.response?.status,
      ...(error.response?.data ?? {}),
    };

    return Promise.reject(err);
  }
);

export async function apiLayer<Response = unknown>(
  path: string,
  options: AxiosRequestConfig = {}
): Promise<Response> {
  const response = await api({
    url: path,
    method: options.method || "GET",
    data: options.data || undefined,
    headers: options.headers,
    params: options.params,
  });

  return response.data as Response;
}
