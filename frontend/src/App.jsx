import React, { useEffect, useState } from 'react';
     import { useTranslation } from 'react-i18next';
     import './index.css';

     function App() {
       const { t, i18n } = useTranslation();
       const [events, setEvents] = useState([]);

       useEffect(() => {
         // Placeholder for fetching events from backend
         setEvents([{ id: 1, title: 'Sample Event', description: 'Test', date: '2025-12-01', city: 'Kyiv', category: 'Concert', price: 1000000, status: 'approved' }]);
       }, []);

       return (
         <div className="container mx-auto p-4">
           <h1 className="text-2xl font-bold">{t('welcome')}</h1>
           <button onClick={() => i18n.changeLanguage(i18n.language === 'en' ? 'uk' : 'en')}>
             {t('switch_language')}
           </button>
           <div>
             {events.map(event => (
               <div key={event.id} className="border p-4 my-2">
                 <h2>{event.title}</h2>
                 <p>{event.description}</p>
                 <p>{t('date')}: {event.date}</p>
                 <p>{t('city')}: {event.city}</p>
                 <p>{t('category')}: {event.category}</p>
                 <p>{t('price')}: {event.price / 1000000} ICP</p>
               </div>
             ))}
           </div>
         </div>
       );
     }

     export default App;