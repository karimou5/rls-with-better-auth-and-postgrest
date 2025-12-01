import { Elysia } from "elysia";
import { cors } from "@elysiajs/cors";
import { SignJWT } from "jose";
import { auth } from "./lib/auth";

// Generate JWT for PostgREST
async function generatePostgRESTJWT(userId: string, email: string) {
  const secret = new TextEncoder().encode(process.env.BETTER_AUTH_SECRET);

  return await new SignJWT({
    sub: userId,
    userId: userId,
    email: email,
    role: "authenticated"
  })
    .setProtectedHeader({ alg: "HS256", typ: "JWT" })
    .setIssuedAt()
    .setExpirationTime("1h")
    .sign(secret);
}

// user middleware (compute user and session and pass to routes)
const betterAuth = new Elysia({ name: "better-auth" })
  .mount(auth.handler)
  .macro({
    auth: {
      async resolve({ status, request: { headers } }) {
        const session = await auth.api.getSession({
          headers,
        });

        if (!session) return status(401);

        return {
          user: session.user,
          session: session.session,
        };
      },
    },
  });

const PORT = process.env.PORT || 4000;
const CORS_ORIGIN = process.env.CORS_ORIGIN || "http://localhost:3001";
const POSTGREST_URL = `http://localhost:${process.env.POSTGREST_PORT || 3000}`;

const app = new Elysia()
  .use(
    cors({
      origin: CORS_ORIGIN,
      methods: ["GET", "POST", "PUT", "DELETE", "OPTIONS"],
      credentials: true,
      allowedHeaders: ["Content-Type", "Authorization"],
    })
  )
  .use(betterAuth)
  .get("/", () => "Hello Elysia")
  .get("/user", ({ user }) => user, {
    auth: true,
  })
  .get("/api/postgrest-token", async ({ user }) => {
    const token = await generatePostgRESTJWT(user.id, user.email);
    return { jwt: token };
  }, {
    auth: true,
  })
  // Proxy GET /users - liste tous les users (RLS: uniquement le user connecté)
  .get("/users", async ({ user }) => {
    const jwt = await generatePostgRESTJWT(user.id, user.email);

    const response = await fetch(`${POSTGREST_URL}/user`, {
      headers: {
        "Authorization": `Bearer ${jwt}`,
        "Accept": "application/json"
      }
    });

    if (!response.ok) {
      throw new Error(`PostgREST error: ${response.statusText}`);
    }

    return await response.json();
  }, {
    auth: true,
  })
  // Proxy GET /users/:id - get user by id (RLS: seulement si c'est son ID)
  .get("/users/:id", async ({ user, params: { id }, set }) => {
    const jwt = await generatePostgRESTJWT(user.id, user.email);

    const response = await fetch(`${POSTGREST_URL}/user?id=eq.${id}`, {
      headers: {
        "Authorization": `Bearer ${jwt}`,
        "Accept": "application/json"
      }
    });

    if (!response.ok) {
      set.status = response.status;
      return { error: `PostgREST error: ${response.statusText}` };
    }

    const data = await response.json();

    // Si RLS bloque, PostgREST retourne []
    if (Array.isArray(data) && data.length === 0) {
      set.status = 404;
      return { error: "User not found or access denied" };
    }

    // Retourner le premier élément si c'est un array
    return Array.isArray(data) ? data[0] : data;
  }, {
    auth: true,
  })
  .listen(PORT);

console.log(
  `🦊 Elysia is running at ${app.server?.hostname}:${app.server?.port}`
);
