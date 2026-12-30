import { firebaseAuth } from "./firebase";

export class ApiError extends Error {
  constructor(
    readonly status: number,
    readonly code: string,
    message: string,
  ) {
    super(message);
  }
}

/** Calls the FastAPI backend with the signed-in user's token. A form is sent with its files. */
export async function api<T>(path: string, method = "GET", body?: unknown): Promise<T> {
  const isForm = body instanceof FormData;
  const token = await firebaseAuth().currentUser?.getIdToken();
  const response = await fetch(`${process.env.NEXT_PUBLIC_API_URL}${path}`, {
    method,
    headers: {
      ...(token && { Authorization: `Bearer ${token}` }),
      ...(body !== undefined && !isForm && { "Content-Type": "application/json" }),
    },
    body: body === undefined || isForm ? body : JSON.stringify(body),
  }).catch(() => {
    throw new ApiError(0, "network", "Cannot reach the server. Check your connection.");
  });

  if (response.status === 204) return undefined as T;
  const data = await response.json().catch(() => null);
  if (response.ok) return data as T;
  throw new ApiError(
    response.status,
    data?.error?.code ?? "invalid",
    data?.error?.message ?? validationMessage(data) ?? "Something went wrong. Try again.",
  );
}

/** FastAPI lists every wrong field (422). The first one is enough to help the user. */
function validationMessage(data: { detail?: { loc: string[]; msg: string }[] } | null) {
  const first = data?.detail?.[0];
  if (!first) return undefined;
  const field = first.loc.slice(1).join(" ").replaceAll("_", " ");
  const message = first.msg.replace(/^Value error, /, "");
  return field ? `${field}: ${message}` : message;
}
