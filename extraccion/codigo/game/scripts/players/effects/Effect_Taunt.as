package players.effects
{
   import battle.Battle;
   
   public class Effect_Taunt extends Effect
   {
      
      public function Effect_Taunt(param1:Object, param2:int)
      {
         super(param1,param2);
      }
      
      override protected function InitializeEffect() : void
      {
         super.InitializeEffect();
         _target = TARGET_ENEMY;
         _inmediateConsumption = false;
         _affectsAt = Battle.STATE_UPDATE_EFFECTS_3;
         _isconsumedAt = Battle.STATE_UPDATE_EFFECTS_1;
         if(_target == TARGET_ENEMY)
         {
            _baseHits = 1;
         }
         _hits = _baseHits + int(_effectData.minturns) + Math.ceil(Math.random() * (int(_effectData.maxturns) - int(_effectData.minturns)));
         _isStateEffect = true;
         _isAnnounceable = true;
      }
      
      override public function DoesEffect() : Boolean
      {
         if(!_alienTarget.SearchEffect(_id))
         {
            if(!_alienTarget.SearchEffect(EffectsFactory.PARALYZE))
            {
               if(_source == SOURCE_ITEM)
               {
                  _chance = 100;
               }
               else
               {
                  _chance = int(_effectData.chance);
               }
               return Math.random() <= _chance / 100;
            }
            return false;
         }
         return false;
      }
   }
}

