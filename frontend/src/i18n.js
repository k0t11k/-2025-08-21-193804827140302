import i18n from 'i18next';
     import { initReactI18next } from 'react-i18next';

     i18n
       .use(initReactI18next)
       .init({
         resources: {
           en: {
             translation: {
               welcome: 'Welcome to RevEraICP',
               switch_language: 'Switch to Ukrainian',
               date: 'Date',
               city: 'City',
               category: 'Category',
               price: 'Price'
             }
           },
           uk: {
             translation: {
               welcome: 'Ласкаво просимо до RevEraICP',
               switch_language: 'Переключити на англійську',
               date: 'Дата',
               city: 'Місто',
               category: 'Категорія',
               price: 'Ціна'
             }
           }
         },
         lng: 'en',
         fallbackLng: 'en',
         interpolation: {
           escapeValue: false
         }
       });

     export default i18n;