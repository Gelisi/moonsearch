import type * as MoonBit from "./moonbit.d.ts";

export function ms_search_vector_pq8_json(query_vector_csv: MoonBit.String,
                                          limit: MoonBit.Int,
                                          lang_filter: MoonBit.String,
                                          tier_filter: MoonBit.String): MoonBit.String;

export function ms_search_hybrid_vector_json(query: MoonBit.String,
                                             query_vector_csv: MoonBit.String,
                                             limit: MoonBit.Int,
                                             lang_filter: MoonBit.String,
                                             tier_filter: MoonBit.String,
                                             mmr_lambda_x100: MoonBit.Int): MoonBit.String;

export function ms_search_vector_json(query_vector_csv: MoonBit.String,
                                      limit: MoonBit.Int,
                                      lang_filter: MoonBit.String,
                                      tier_filter: MoonBit.String): MoonBit.String;

export function ms_add_document_with_vector(id: MoonBit.String,
                                            title: MoonBit.String,
                                            body: MoonBit.String,
                                            vector_csv: MoonBit.String,
                                            tags_csv: MoonBit.String,
                                            lang: MoonBit.String,
                                            tier: MoonBit.String): MoonBit.String;

export function ms_evaluate_batch_json(suite_spec: MoonBit.String,
                                       k: MoonBit.Int,
                                       lang_filter: MoonBit.String,
                                       tier_filter: MoonBit.String,
                                       use_synonyms: MoonBit.Bool): MoonBit.String;

export function ms_retrieve_rag_multi_query_diverse_json(queries_csv: MoonBit.String,
                                                         limit: MoonBit.Int,
                                                         lang_filter: MoonBit.String,
                                                         tier_filter: MoonBit.String,
                                                         mmr_lambda_x100: MoonBit.Int,
                                                         use_synonyms: MoonBit.Bool,
                                                         max_chars: MoonBit.Int): MoonBit.String;

export function ms_retrieve_rag_multi_query_json(queries_csv: MoonBit.String,
                                                 limit: MoonBit.Int,
                                                 lang_filter: MoonBit.String,
                                                 tier_filter: MoonBit.String,
                                                 mmr_lambda_x100: MoonBit.Int,
                                                 use_synonyms: MoonBit.Bool,
                                                 max_chars: MoonBit.Int): MoonBit.String;

export function ms_search_multi_query_json(queries_csv: MoonBit.String,
                                           limit: MoonBit.Int,
                                           lang_filter: MoonBit.String,
                                           tier_filter: MoonBit.String,
                                           mmr_lambda_x100: MoonBit.Int,
                                           use_synonyms: MoonBit.Bool,
                                           rrf_k: MoonBit.Double): MoonBit.String;

export function ms_import_corpus_json(json: MoonBit.String): MoonBit.String;

export function ms_export_corpus_json(): MoonBit.String;

export function ms_tokenize_json(text: MoonBit.String,
                                 use_dict: MoonBit.Bool): MoonBit.String;

export function ms_init_api_docs(): MoonBit.String;

export function ms_import_snapshot_b64(b64: MoonBit.String): MoonBit.String;

export function ms_retrieve_rag_context_diverse_json(query: MoonBit.String,
                                                     limit: MoonBit.Int,
                                                     lang_filter: MoonBit.String,
                                                     tier_filter: MoonBit.String,
                                                     mmr_lambda_x100: MoonBit.Int,
                                                     use_synonyms: MoonBit.Bool,
                                                     max_chars: MoonBit.Int): MoonBit.String;

export function ms_retrieve_rag_context_json(query: MoonBit.String,
                                             limit: MoonBit.Int,
                                             lang_filter: MoonBit.String,
                                             tier_filter: MoonBit.String,
                                             mmr_lambda_x100: MoonBit.Int,
                                             use_synonyms: MoonBit.Bool,
                                             max_chars: MoonBit.Int): MoonBit.String;

export function ms_did_you_mean_json(query: MoonBit.String): MoonBit.String;

export function ms_explain_json(doc_id: MoonBit.String,
                                query: MoonBit.String,
                                model: MoonBit.String): MoonBit.String;

export function ms_export_snapshot_sq8_b64(): MoonBit.String;

export function ms_export_snapshot_b64(): MoonBit.String;

export function ms_facets_json(lang_filter: MoonBit.String,
                               tier_filter: MoonBit.String): MoonBit.String;

export function ms_suggest_json(prefix: MoonBit.String,
                                limit: MoonBit.Int): MoonBit.String;

export function ms_search_decay_json(query: MoonBit.String,
                                     mode: MoonBit.String,
                                     limit: MoonBit.Int,
                                     lang_filter: MoonBit.String,
                                     tier_filter: MoonBit.String,
                                     mmr_lambda_x100: MoonBit.Int,
                                     decay_key: MoonBit.String,
                                     decay_origin: MoonBit.Double,
                                     decay_scale: MoonBit.Double,
                                     decay_weight_x100: MoonBit.Int): MoonBit.String;

export function ms_search_json(query: MoonBit.String,
                               mode: MoonBit.String,
                               limit: MoonBit.Int,
                               lang_filter: MoonBit.String,
                               tier_filter: MoonBit.String,
                               mmr_lambda_x100: MoonBit.Int): MoonBit.String;

export function ms_remove_document(id: MoonBit.String): MoonBit.String;

export function ms_remove_markdown(doc_id: MoonBit.String): MoonBit.String;

export function ms_apply_delta_b64(b64: MoonBit.String): MoonBit.String;

export function ms_update_markdown_delta_json(doc_id: MoonBit.String,
                                              markdown: MoonBit.String,
                                              tags_csv: MoonBit.String): MoonBit.String;

export function ms_add_markdown(doc_id: MoonBit.String,
                                markdown: MoonBit.String,
                                tags_csv: MoonBit.String): MoonBit.String;

export function ms_index_markdown(doc_id: MoonBit.String,
                                  markdown: MoonBit.String,
                                  tags_csv: MoonBit.String): MoonBit.Int;

export function ms_add_document(id: MoonBit.String,
                                title: MoonBit.String,
                                body: MoonBit.String,
                                tags_csv: MoonBit.String,
                                lang: MoonBit.String,
                                tier: MoonBit.String): MoonBit.String;

export function ms_init_demo(): MoonBit.String;

export function ms_reset(): MoonBit.String;

export function ms_stats_json(): MoonBit.String;
