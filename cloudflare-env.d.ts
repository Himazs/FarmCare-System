declare namespace Cloudflare {
  interface Env {
    DB?: D1Database;
    FARMCARE_ACCOUNTS?: string;
    BUCKET?: R2Bucket;
  }
}
