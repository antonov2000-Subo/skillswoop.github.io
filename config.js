/* Настройки проекта. Вставьте URL и anon/public key из Supabase → Project Settings → API.
   anon key можно использовать в браузере ТОЛЬКО вместе с включёнными RLS-политиками из schema.sql.
   Никогда не вставляйте service_role key сюда. */
window.SKILLSWAP_CONFIG = {
  SUPABASE_URL: "https://bpmaysumfqkogdywtooi.supabase.co/rest/v1/",
  SUPABASE_ANON_KEY: "sb_publishable_1PT2v72ovSzYiA2_JRFBzA_iCqXCrga",
  /* GunDB P2P: публичные relay-узлы. Чат комнаты публичен для тех, кто знает имя комнаты.
     Не отправляйте здесь пароли, телефоны или другую чувствительную информацию. */
  GUN_PEERS: ["https://gun-manhattan.herokuapp.com/gun"]
};
