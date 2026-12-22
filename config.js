/* Настройки проекта. Вставьте URL и anon/public key из Supabase → Project Settings → API.
   anon key можно использовать в браузере ТОЛЬКО вместе с включёнными RLS-политиками из schema.sql.
   Никогда не вставляйте service_role key сюда. */
window.SKILLSWAP_CONFIG = {
  SUPABASE_URL: "https://YOUR-PROJECT.supabase.co",
  SUPABASE_ANON_KEY: "YOUR_SUPABASE_ANON_KEY",
  /* GunDB P2P: публичные relay-узлы. Чат комнаты публичен для тех, кто знает имя комнаты.
     Не отправляйте здесь пароли, телефоны или другую чувствительную информацию. */
  GUN_PEERS: ["https://gun-manhattan.herokuapp.com/gun"]
};