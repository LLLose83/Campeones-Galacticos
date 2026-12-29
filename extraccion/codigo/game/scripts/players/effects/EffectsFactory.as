package players.effects
{
   public class EffectsFactory
   {
      
      public static const HEAL:String = "Heal";
      
      public static const COURAGE:String = "Courage";
      
      public static const HARDNESS:String = "Hardness";
      
      public static const ADRENALIN:String = "Adrenalin";
      
      public static const PURIFY:String = "Purify";
      
      public static const DAMAGE_REDUCTION:String = "Damage_Reduction";
      
      public static const DEFENSE_RECHARGE:String = "Defense_Recharge";
      
      public static const HP_REGENERATION:String = "HP_regeneration";
      
      public static const POISON:String = "Poison";
      
      public static const BURN:String = "Burn";
      
      public static const BLIND:String = "Blind";
      
      public static const WEAKENING:String = "Weakening";
      
      public static const BRAKE:String = "Brake";
      
      public static const TAUNT:String = "Taunt";
      
      public static const PARALYZE:String = "Paralyze";
      
      public static const TRAPPED:String = "Trapped";
      
      public static const DRAIN:String = "Drain";
      
      public static const WIPE:String = "Wipe";
      
      public static const RECHARGE:String = "Recharge";
      
      public static const INVULNERABILITY:String = "Invulnerability";
      
      public static const BONUS_XP:String = "Bonusxp";
      
      public static const BONUS_GOLD:String = "Bonusgold";
      
      public static const REVIVE:String = "Revive";
      
      public static const DOUBLE_ACTION:String = "Doubleaction";
      
      public function EffectsFactory()
      {
         super();
      }
      
      public static function CreateEffect(param1:Object, param2:int) : Effect
      {
         var _loc3_:Effect = null;
         switch(String(param1.id))
         {
            case HP_REGENERATION:
               _loc3_ = new Effect_HP_Regeneration(param1,param2);
               break;
            case POISON:
               _loc3_ = new Effect_Poison(param1,param2);
               break;
            case BURN:
               _loc3_ = new Effect_Burn(param1,param2);
               break;
            case COURAGE:
               _loc3_ = new Effect_Courage(param1,param2);
               break;
            case HARDNESS:
               _loc3_ = new Effect_Hardness(param1,param2);
               break;
            case ADRENALIN:
               _loc3_ = new Effect_Adrenalin(param1,param2);
               break;
            case BLIND:
               _loc3_ = new Effect_Blind(param1,param2);
               break;
            case WEAKENING:
               _loc3_ = new Effect_Weakening(param1,param2);
               break;
            case BRAKE:
               _loc3_ = new Effect_Brake(param1,param2);
               break;
            case TAUNT:
               _loc3_ = new Effect_Taunt(param1,param2);
               break;
            case PARALYZE:
               _loc3_ = new Effect_Paralyze(param1,param2);
               break;
            case TRAPPED:
               _loc3_ = new Effect_Trapped(param1,param2);
               break;
            case HEAL:
               _loc3_ = new Effect_Heal(param1,param2);
               break;
            case RECHARGE:
               _loc3_ = new Effect_Recharge(param1,param2);
               break;
            case PURIFY:
               _loc3_ = new Effect_Purify(param1,param2);
               break;
            case WIPE:
               _loc3_ = new Effect_Wipe(param1,param2);
               break;
            case DAMAGE_REDUCTION:
               _loc3_ = new Effect_DamageReduction(param1,param2);
               break;
            case DEFENSE_RECHARGE:
               _loc3_ = new Effect_Defense_Recharge(param1,param2);
               break;
            case INVULNERABILITY:
               _loc3_ = new Effect_Invulnerability(param1,param2);
               break;
            case DRAIN:
               _loc3_ = new Effect_Drain(param1,param2);
               break;
            case BONUS_XP:
               _loc3_ = new Effect_BonusExp(param1,param2);
               break;
            case BONUS_GOLD:
               _loc3_ = new Effect_BonusGold(param1,param2);
               break;
            case REVIVE:
               _loc3_ = new Effect_Revive(param1,param2);
               break;
            case DOUBLE_ACTION:
               _loc3_ = new Effect_DoubleAction(param1,param2);
         }
         return _loc3_;
      }
      
      public static function GetStatsAfectedByEffect(param1:String) : String
      {
         var _loc2_:String = null;
         switch(param1)
         {
            case HEAL:
               _loc2_ = "+hp";
               break;
            case HP_REGENERATION:
               _loc2_ = "+hp";
               break;
            case RECHARGE:
               _loc2_ = "+mp";
               break;
            case DRAIN:
               _loc2_ = "-mp";
               break;
            case COURAGE:
               _loc2_ = "+str";
               break;
            case HARDNESS:
               _loc2_ = "+def";
               break;
            case ADRENALIN:
               _loc2_ = "+agl";
               break;
            case BLIND:
               _loc2_ = "-str";
               break;
            case WEAKENING:
               _loc2_ = "-def";
               break;
            case BRAKE:
               _loc2_ = "-agl";
         }
         return _loc2_;
      }
   }
}

