# Class 2: Connect dbt to Snowflake (key pair auth)

Video: https://youtu.be/lKzSlCZHQBo

1. Run `setup-snowflake.sql` in a Snowsight worksheet. It is safe to rerun.
2. Make a key pair (Git Bash / PowerShell with OpenSSL):
   `openssl genrsa 2048 | openssl pkcs8 -topk8 -inform PEM -out rsa_key.p8 -nocrypt`
   `openssl rsa -in rsa_key.p8 -pubout -out rsa_key.pub`
3. `ALTER USER DBT_USER SET RSA_PUBLIC_KEY='<public key body>';` then `DESC USER DBT_USER;`
4. In the dbt platform: Snowflake connection, development credentials (key pair, user DBT_USER, role QUICKBITE_DBT_ROLE, warehouse DBT_WH), Test connection.
5. Fork [quickbite-dbt](https://github.com/AnalyticsWithSushil/quickbite-dbt), connect it, run `dbt build --vars '{use_seed_data: true}'`.

Never commit `rsa_key.p8`. The private key goes into dbt and nowhere else.

Errors you may meet:
- `Could not deserialize key data`: private key pasted without its BEGIN / END lines.
- `JWT token is invalid`: the public key in Snowflake doesn't match.
- `Insufficient privileges`: a grant is missing; rerun the setup script.
